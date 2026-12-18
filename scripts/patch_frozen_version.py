"""Cambia la versión grabada en el Xomacito.exe congelado (PyInstaller).

La versión vive en el script de entrada ``main`` del CArchive, que PyInstaller
guarda sin comprimir. Se sustituyen cadenas de la misma longitud, así que no
cambia ningún desplazamiento del archivo.
"""
from __future__ import annotations

import argparse
import hashlib
import struct
import sys
from pathlib import Path

COOKIE = b"MEI\x0c\x0b\x0a\x0b\x0e"


def toc_entries(data: bytes):
    pos = data.rfind(COOKIE)
    if pos < 0:
        raise SystemExit("No es un ejecutable de PyInstaller.")
    _magic, pkg_len, toc_off, toc_len, _pyver, _lib = struct.unpack_from("!8sIIii64s", data, pos)
    start = len(data) - pkg_len
    toc = data[start + toc_off:start + toc_off + toc_len]
    p = 0
    while p < len(toc):
        entry_len, off, length, ulen, flag, typecode = struct.unpack_from("!IIIIBc", toc, p)
        name = toc[p + 18:p + entry_len].rstrip(b"\0").decode()
        yield name, start + off, length, ulen, flag, typecode
        p += entry_len


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", type=Path)
    parser.add_argument("--from-public", required=True)
    parser.add_argument("--to-public", required=True)
    parser.add_argument("--from-internal", required=True)
    parser.add_argument("--to-internal", required=True)
    parser.add_argument("--expect-sha256", default="")
    args = parser.parse_args()

    data = bytearray(args.exe.read_bytes())
    digest = hashlib.sha256(data).hexdigest()
    print(f"SHA-256 original: {digest}")
    if args.expect_sha256 and digest != args.expect_sha256.lower():
        raise SystemExit("El Xomacito.exe base no es el esperado.")

    pairs = [(args.from_public, args.to_public), (args.from_internal, args.to_internal)]
    for old, new in pairs:
        if len(old) != len(new):
            raise SystemExit(f"{old!r} y {new!r} deben tener la misma longitud.")

    entry = next((e for e in toc_entries(bytes(data)) if e[0] == "main"), None)
    if entry is None:
        raise SystemExit("No se encontró el script de entrada 'main'.")
    _name, off, length, _ulen, flag, _tc = entry
    if flag:
        raise SystemExit("El script de entrada está comprimido; este parche no aplica.")
    blob = bytes(data[off:off + length])
    for old, new in pairs:
        # En marshal las cadenas cortas van precedidas de su longitud (1 byte).
        needle = bytes([len(old)]) + old.encode()
        count = blob.count(needle)
        if count != 1:
            raise SystemExit(f"Se esperaba 1 aparición de {old!r} y hay {count}.")
        blob = blob.replace(needle, bytes([len(new)]) + new.encode())
    data[off:off + length] = blob
    args.exe.write_bytes(bytes(data))
    print(f"Versión cambiada a {args.to_public} ({args.to_internal}).")
    print(f"SHA-256 nuevo: {hashlib.sha256(data).hexdigest()}")
    # comprobación: el bloque sigue siendo marshal válido para el mismo Python
    if sys.version_info[:2] == (3, 12):
        import marshal
        code = marshal.loads(blob)
        assert args.to_public in code.co_consts and args.to_internal in code.co_consts
        print("Comprobado con marshal.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
