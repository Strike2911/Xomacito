"""Sustituye módulos de Python dentro del Xomacito.exe congelado (PyInstaller 6, onedir).

Cada módulo se compila desde src/ con el mismo Python que congeló la app (3.12) y se
guarda en el PYZ. El PYZ es la última entrada de datos del CArchive, así que se
reconstruye el PYZ, se recoloca la tabla del CArchive y se reescribe la cookie.

Uso:
    python scripts/patch_frozen_module.py dist/Xomacito.exe src.core.video_quality [...]
"""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import marshal
import struct
import sys
import zlib
from pathlib import Path

COOKIE = b"MEI\x0c\x0b\x0a\x0b\x0e"
COOKIE_FMT = "!8sIIii64s"
ENTRY_FMT = "!IIIIBc"
ROOT = Path(__file__).resolve().parents[1]


def read_carchive(data: bytes):
    pos = data.rfind(COOKIE)
    if pos < 0 or pos + struct.calcsize(COOKIE_FMT) != len(data):
        raise SystemExit("No es un ejecutable de PyInstaller con la cookie al final.")
    cookie = list(struct.unpack_from(COOKIE_FMT, data, pos))
    pkg_len, toc_off, toc_len = cookie[1], cookie[2], cookie[3]
    start = len(data) - pkg_len
    toc = data[start + toc_off:start + toc_off + toc_len]
    entries, p = [], 0
    while p < len(toc):
        entry_len, off, length, ulen, flag, typecode = struct.unpack_from(ENTRY_FMT, toc, p)
        raw_name = toc[p + 18:p + entry_len]
        entries.append({"raw_name": raw_name, "off": off, "len": length, "ulen": ulen,
                        "flag": flag, "type": typecode,
                        "data": data[start + off:start + off + length]})
        p += entry_len
    return start, cookie, entries


def write_carchive(data: bytes, start: int, cookie: list, entries: list) -> bytes:
    body = bytearray()
    toc = bytearray()
    for e in entries:
        e["off"] = len(body)
        body += e["data"]
        entry_len = struct.calcsize(ENTRY_FMT) + len(e["raw_name"])
        toc += struct.pack(ENTRY_FMT, entry_len, e["off"], len(e["data"]), e["ulen"], e["flag"], e["type"])
        toc += e["raw_name"]
    toc_off = len(body)
    pkg_len = toc_off + len(toc) + struct.calcsize(COOKIE_FMT)
    cookie = list(cookie)
    cookie[1], cookie[2], cookie[3] = pkg_len, toc_off, len(toc)
    return bytes(data[:start]) + bytes(body) + bytes(toc) + struct.pack(COOKIE_FMT, *cookie)


def compile_module(name: str, frozen_prefix: str):
    rel = Path(*name.split("."))
    path = ROOT / rel.with_suffix(".py")
    if not path.exists():
        path = ROOT / rel / "__init__.py"
    source = path.read_text(encoding="utf-8")
    filename = frozen_prefix + str(path.relative_to(ROOT)).replace("/", "\\")
    return compile(source, filename, "exec", dont_inherit=True, optimize=0)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", type=Path)
    parser.add_argument("modules", nargs="+")
    args = parser.parse_args()
    if sys.version_info[:2] != (3, 12):
        raise SystemExit("Hay que usar Python 3.12, el mismo que congeló Xomacito.")

    data = args.exe.read_bytes()
    print(f"SHA-256 antes: {hashlib.sha256(data).hexdigest()}")
    start, cookie, entries = read_carchive(data)
    pyz_entry = next(e for e in entries if e["type"] == b"z")
    pyz = pyz_entry["data"]
    if pyz[:4] != b"PYZ\0" or pyz[4:8] != importlib.util.MAGIC_NUMBER:
        raise SystemExit("El PYZ no es de Python 3.12.")
    toc_off = struct.unpack("!i", pyz[8:12])[0]
    toc = marshal.loads(pyz[toc_off:])
    index = {name: i for i, (name, _info) in enumerate(toc)}

    blob = bytearray(pyz[:toc_off])
    for name in args.modules:
        if name not in index:
            raise SystemExit(f"{name} no está en el PYZ.")
        typecode, old_off, old_len = toc[index[name]][1]
        old_code = marshal.loads(zlib.decompress(pyz[old_off:old_off + old_len]))
        prefix = old_code.co_filename[: len(old_code.co_filename) - len(name.replace(".", "\\")) - 3]
        code = compile_module(name, prefix if old_code.co_filename.endswith(".py") else "")
        payload = zlib.compress(marshal.dumps(code), 9)
        toc[index[name]] = (name, (typecode, len(blob), len(payload)))
        blob += payload
        print(f"{name}: {old_len} -> {len(payload)} bytes ({code.co_filename})")
    new_toc_off = len(blob)
    blob += marshal.dumps(toc)
    blob[8:12] = struct.pack("!i", new_toc_off)
    pyz_entry["data"] = bytes(blob)
    pyz_entry["ulen"] = len(blob)

    out = write_carchive(data, start, cookie, entries)
    args.exe.write_bytes(out)

    # comprobación: volver a leer y cargar cada módulo cambiado
    start2, _c, entries2 = read_carchive(out)
    pyz2 = next(e for e in entries2 if e["type"] == b"z")["data"]
    toc2 = dict(marshal.loads(pyz2[struct.unpack("!i", pyz2[8:12])[0]:]))
    for name in args.modules:
        _t, off, length = toc2[name]
        code = marshal.loads(zlib.decompress(pyz2[off:off + length]))
        assert code.co_code == compile_module(name, "").co_code, name
    main_entry = next(e for e in entries2 if e["raw_name"].rstrip(b"\0") == b"main")
    marshal.loads(main_entry["data"])
    print(f"SHA-256 después: {hashlib.sha256(out).hexdigest()}  ({len(out)} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
