"""Genera las páginas de xomacito.com a partir de plantillas compartidas.

Uso: python build.py   (escribe en public/)
"""
from __future__ import annotations

import html
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "public"

# Versión de Windows por defecto (el sitio la actualiza solo desde GitHub al cargar)
WIN_TAG = "v4.0.48"
WIN_VER = "1.4.8"
WIN_SIZE = "255 MB"
WIN_URL = f"https://github.com/Strike2911/Xomacito/releases/download/{WIN_TAG}/Xomacito-{WIN_VER}-Setup.exe"
MAC_VER = "1.2.9"
MAC_URL = "https://github.com/Strike2911/Xomacito/releases/download/v4.0.28/Xomacito-1.2.9-arm64.dmg"
REPO = "https://github.com/Strike2911/Xomacito"
V = "20261217b"

ARROW = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>'
DOWN = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v13M6 11l6 6 6-6M5 21h14"/></svg>'
WIN = '<svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M3 5.5 10.5 4.5v7H3zM11.5 4.4 21 3v8.5h-9.5zM3 12.5h7.5v7L3 18.5zM11.5 12.5H21V21l-9.5-1.4z"/></svg>'
APPLE = '<svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M16.4 12.6c0-2.4 2-3.6 2.1-3.7-1.1-1.7-2.9-1.9-3.5-1.9-1.5-.2-2.9.9-3.7.9-.8 0-1.9-.9-3.2-.8-1.6 0-3.1 1-4 2.4-1.7 3-.4 7.4 1.2 9.8.8 1.2 1.8 2.5 3 2.4 1.2 0 1.7-.8 3.1-.8 1.5 0 1.9.8 3.2.8 1.3 0 2.2-1.2 3-2.4.9-1.4 1.3-2.7 1.3-2.8 0 0-2.5-1-2.5-3.9zM14 5.5c.7-.8 1.1-1.9 1-3-.9 0-2.1.6-2.8 1.4-.6.7-1.2 1.8-1 2.9 1 .1 2.1-.5 2.8-1.3z"/></svg>'


def icon(path: str) -> str:
    return f'<div class="ico"><svg viewBox="0 0 24 24" fill="none" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{path}</svg></div>'


def head(title: str, desc: str, path: str, og: str = "/og.png") -> str:
    url = "https://xomacito.com" + path
    return f"""<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<meta name="description" content="{html.escape(desc)}">
<link rel="canonical" href="{url}">
<meta name="theme-color" content="#050507">
<meta property="og:type" content="website">
<meta property="og:url" content="{url}">
<meta property="og:title" content="{html.escape(title)}">
<meta property="og:description" content="{html.escape(desc)}">
<meta property="og:image" content="https://xomacito.com{og}">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="/favicon.png">
<link rel="apple-touch-icon" href="/img/logo-256.png">
<link rel="preload" href="/fonts/archivo-latin-standard-normal.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/css/site.css?v={V}">
<script src="/js/bg.js?v={V}" defer></script>
<script src="/js/site.js?v={V}" defer></script>
</head>
<body>
<a class="skip" href="#contenido">Saltar al contenido</a>
<div class="grain" aria-hidden="true"></div>
"""


def nav(active: str = "") -> str:
    def link(href: str, label: str, key: str) -> str:
        cur = ' aria-current="page"' if key == active else ""
        return f'<a href="{href}"{cur}>{label}</a>'
    return f"""<header class="nav">
  <div class="wrap bar">
    <a class="brand" href="/" aria-label="Xomacito, inicio"><img src="/img/logo-256.png" alt="" width="30" height="30">XOMACITO</a>
    <nav class="links" aria-label="Principal">
      {link('/#funciones', 'Funciones', 'funciones')}
      {link('/actualizaciones', 'Novedades', 'novedades')}
      {link('/#equipo', 'Equipo', 'equipo')}
      {link('/#preguntas', 'Preguntas', 'preguntas')}
      {link('/otros-proyectos', 'Otros proyectos', 'otros')}
    </nav>
    <button class="menu-toggle" type="button" aria-expanded="false">Menú</button>
    <a class="btn btn-primary" href="/#descargas">Descargar <small data-win-ver>{WIN_VER}</small></a>
  </div>
</header>
"""


def footer() -> str:
    return f"""<footer>
  <div class="wrap row">
    <a class="brand" href="/"><img src="/img/logo-256.png" alt="" width="30" height="30">XOMACITO</a>
    <span>Tu descargador. Tu archivo. Tu control.</span>
    <nav aria-label="Pie">
      <a href="/actualizaciones">Novedades</a>
      <a href="/otros-proyectos">Otros proyectos</a>
      <a href="https://ayuda.xomacito.com/">Ayuda</a>
      <a href="{REPO}">GitHub</a>
    </nav>
  </div>
  <div class="wrap" style="margin-top:14px">Creado por Strike · Optimizado con Maog · Mac por Playera</div>
</footer>
</body>
</html>
"""


def index() -> str:
    letters = "".join(f'<span style="--i:{i}">{c}</span>' for i, c in enumerate("XOMACITO"))
    feats = [
        ("c-4", '<path d="M12 3v12M7 10l5 5 5-5"/><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2" stroke="#fff"/>', "Descarga lo que necesitas",
         "Pega un enlace y elige calidad, solo audio o el video completo. Xomacito busca el audio original y te avisa del formato antes de bajar.",
         '<div class="chips"><span>YouTube y Shorts</span><span>TikTok</span><span>Instagram</span><span>X</span><span>Vimeo</span><span>Twitch</span><span>y cientos más</span></div>', "Motor 2026.12"),
        ("c-2", '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M20 4 8.1 15.9M14.5 14.5 20 20M8.1 8.1 12 12"/>', "Recorta al fotograma",
         "Zoom de hasta 16× con fotogramas reales y la onda de audio.", '<div class="trim" aria-hidden="true"></div>', ""),
        ("c-2", '<path d="M4 4h6v16H4zM14 4l6 1.5-3 15-6-1.5z"/>', "Tu biblioteca",
         "Videos, audios y recursos ordenados, con metadatos y recortes que conservan el original.", "", ""),
        ("c-2", '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M7 9v6M10 9h2.5a1.5 1.5 0 0 1 0 3H10m0 0v3M16 15v-3.5"/>', "Listo para Premiere",
         "Prepara copias compatibles con la misma resolución y FPS. Xomacito Link las importa por ti.", "", ""),
        ("c-2", '<circle cx="12" cy="12" r="9"/><circle cx="8.5" cy="10" r="1.2"/><circle cx="12" cy="7.5" r="1.2"/><circle cx="15.5" cy="10" r="1.2"/><path d="M12 21a3 3 0 0 1 0-6"/>', "Temas que se adaptan",
         "Pon una imagen de fondo y Xomacito toma sus colores. O quédate con Aurora: negro limpio.",
         '<div class="palette" aria-hidden="true"><i style="--d:0;background:#b9b4ff"></i><i style="--d:1;background:#e9b6af"></i><i style="--d:2;background:#7ee0b0"></i><i style="--d:3;background:#fff"></i></div>', "Nuevo"),
        ("c-6", '<path d="M5 9V4l4 3h6l4-3v5a7 7 0 0 1-14 0z"/><path d="M9 13h.01M15 13h.01M10.5 16h3"/>', "Gatos, cajas y temporada",
         "Cada 10 descargas válidas ganas saldo virtual para abrir cajas y coleccionar personajes animados. Sin pagos, sin suscripciones: solo por usar la app.",
         '<div class="chips"><span>149 personajes</span><span>Regalo diario</span><span>Probabilidades visibles</span><span>Scoreboard</span></div>', ""),
    ]
    cards = []
    for i, (span, svg, title, text, extra, tag) in enumerate(feats):
        tag_html = f'<span class="tag">{tag}</span>' if tag else ""
        cards.append(f'<article class="card {span} rv" style="--d:{(i % 3) * 0.08:.2f}s">{tag_html}{icon(svg)}<h3>{title}</h3><p>{text}</p>{extra}</article>')
    words = ["Descarga", "<em>Recorta</em>", "Organiza", "Premiere", "<em>Aurora</em>", "Shorts", "Audio original", "<em>Temas</em>", "Gatos"]
    marquee = "".join(f"<span>{w}</span>" for w in words * 2)
    return head("Xomacito — Descarga, recorta y prepara videos", "Descarga y recorta videos en Windows y Mac. Gratis, sin suscripciones, con un diseño que se adapta a ti.", "/") + nav() + f"""
<main id="contenido">
<section class="hero wrap" id="descargas">
  <p class="kicker rv"><span class="dot"></span><span>Windows <span data-win-ver>{WIN_VER}</span> · Mac {MAC_VER} · Gratis</span></p>
  <h1 aria-label="Xomacito"><span class="kinetic" aria-hidden="true">{letters}</span></h1>
  <p class="lead rv" style="--d:.5s"><b>Descarga, recorta y prepara</b> tus videos para editar. Del enlace a la línea de tiempo en segundos.</p>
  <div class="cta rv" style="--d:.65s">
    <a class="btn btn-primary" data-win href="{WIN_URL}">{WIN} Descargar para Windows <span class="arrow">{DOWN}</span></a>
    <a class="btn btn-glass" href="{MAC_URL}">{APPLE} Mac · Apple Silicon <span class="arrow">{DOWN}</span></a>
  </div>
  <p class="cta-meta rv" style="--d:.8s">Windows 10/11 · 64 bits · <span data-win-ver>{WIN_VER}</span> · <span data-win-size>{WIN_SIZE}</span> &nbsp;·&nbsp; macOS 26+ (M1 o superior) &nbsp;·&nbsp; <a href="https://ayuda.xomacito.com/">¿Windows bloqueó Xomacito?</a></p>
  <span class="corner l">Lima · Hecho por Strike</span>
  <span class="corner r">Desliza<i class="scroll-cue"></i></span>
</section>

<section class="wrap showcase rv" aria-label="Captura de Xomacito">
  <div class="frame">
    <div class="chrome"><i></i><i></i><i></i><span>XOMACITO · AURORA</span></div>
    <div class="swap">
      <img src="/img/temas.webp" alt="Xomacito con el tema Aurora: tarjetas de temas sobre fondo negro" width="1400" height="940">
      <img src="/img/temas-imagen.webp" alt="Xomacito adaptando sus colores a una imagen de fondo" width="1400" height="940" loading="lazy">
    </div>
  </div>
</section>

<div class="marquee" aria-hidden="true"><div class="track">{marquee}</div></div>

<section class="sec wrap" id="funciones">
  <div class="sec-head">
    <p class="kicker rv">Funciones</p>
    <h2 class="rv">Todo el flujo, <span class="grad">en una sola app.</span></h2>
    <p class="rv">Sin anuncios, sin cuentas obligatorias y sin suscripciones. Tus archivos se quedan en tu PC.</p>
  </div>
  <div class="bento">{''.join(cards)}</div>
  <div class="stats">
    <div class="stat rv"><span class="n" data-to="16" data-suffix="×">16×</span><span class="l">zoom de recorte</span></div>
    <div class="stat rv" style="--d:.08s"><span class="n" data-to="149">149</span><span class="l">personajes coleccionables</span></div>
    <div class="stat rv" style="--d:.16s"><span class="n" data-to="14">14</span><span class="l">temas, más los tuyos</span></div>
    <div class="stat rv" style="--d:.24s"><span class="n" data-to="0">0</span><span class="l">suscripciones</span></div>
  </div>
</section>

<section class="sec wrap" id="novedades">
  <div class="sec-head">
    <p class="kicker rv"><span class="dot"></span>Última versión · 17 dic 2026</p>
    <h2 class="rv">Xomacito 1.4.8 <span class="grad">Aurora.</span></h2>
  </div>
  <div class="release">
    <article class="card rv l">
      <h3>Un acabado nuevo, por dentro y por fuera</h3>
      <ul>
        <li><b>01</b><span>Estética Aurora: negro limpio, pestañas tipo píldora y cambios de página con desenfoque de movimiento.</span></li>
        <li><b>02</b><span>Los temas toman los colores de tu imagen de fondo. Cada tema usa su propia paleta.</span></li>
        <li><b>03</b><span>Motor de descargas 2026.12: arregla «This video is not available» en YouTube y Shorts.</span></li>
        <li><b>04</b><span>TikTok e Instagram ya no fallan por diferencias mínimas de resolución.</span></li>
      </ul>
      <div class="cta" style="justify-content:flex-start;margin-top:30px">
        <a class="btn btn-glass" href="/actualizaciones/xomacito-1-4-8">Ver todos los cambios <span class="arrow">{ARROW}</span></a>
      </div>
    </article>
    <div class="card shot rv r"><img src="/img/temas-imagen.webp" alt="Temas que se adaptan a la imagen" loading="lazy" width="1400" height="940"></div>
  </div>
</section>

<section class="sec wrap" id="equipo">
  <div class="sec-head">
    <p class="kicker rv">Equipo</p>
    <h2 class="rv">Quiénes hacemos <span class="grad">Xomacito.</span></h2>
  </div>
  <div class="team">
    <a class="card member rv" href="https://github.com/Strike2911"><img src="/strike.gif" alt="Strike" loading="lazy"><div><h3>Strike</h3><p>Creador y diseño</p></div></a>
    <div class="card member rv" style="--d:.08s"><img src="/maog.png" alt="Maog" loading="lazy"><div><h3>Maog</h3><p>Socio principal · optimización</p></div></div>
    <div class="card member rv" style="--d:.16s"><img src="/team/playera.png" alt="Playera" loading="lazy"><div><h3>Playera</h3><p>Programación de la versión Mac</p></div></div>
  </div>
</section>

<section class="sec wrap" id="preguntas">
  <div class="sec-head">
    <p class="kicker rv">Preguntas frecuentes</p>
    <h2 class="rv">Lo que necesitas <span class="grad">saber.</span></h2>
  </div>
  <div class="faq">
    <details class="rv" open><summary>¿Qué descarga elijo?</summary><div class="a">En Windows, el instalador completo sirve para instalar, reinstalar o actualizar. Si ya tienes Xomacito, la app te avisa sola cuando hay una versión nueva y se actualiza con un clic. En Mac, descarga el DMG.</div></details>
    <details class="rv"><summary>¿Qué necesito para usarlo?</summary><div class="a">Windows 10 (1809 o posterior) u 11 de 64 bits, o un Mac con Apple Silicon (M1 o superior) y macOS 26 o posterior. El DMG no funciona en Mac con Intel. Necesitas conexión a internet para descargar.</div></details>
    <details class="rv"><summary>Windows bloqueó Xomacito al abrirlo</summary><div class="a">Es un aviso habitual en apps nuevas sin firma comercial. Te explicamos paso a paso cómo abrirlo en <a href="https://ayuda.xomacito.com/">ayuda.xomacito.com</a>.</div></details>
    <details class="rv"><summary>¿Cuesta algo?</summary><div class="a">No. Xomacito es gratis y no tiene suscripciones. El saldo de las cajas es virtual y se gana usando la app.</div></details>
    <details class="rv"><summary>Encontré un problema</summary><div class="a">Cuéntanos en <a href="{REPO}/issues">GitHub Issues</a>, con el enlace y una captura si puedes.</div></details>
  </div>
</section>

<section class="final wrap">
  <p class="kicker rv">Xomacito <span data-win-ver>{WIN_VER}</span></p>
  <h2 class="rv">Del enlace a la edición. <span class="grad">A tu manera.</span></h2>
  <div class="cta rv">
    <a class="btn btn-primary" data-win href="{WIN_URL}">{WIN} Descargar gratis <span class="arrow">{DOWN}</span></a>
    <a class="btn btn-glass" href="{REPO}">Código fuente <span class="arrow">{ARROW}</span></a>
  </div>
</section>
</main>
""" + footer()


RELEASES = [
    {
        "slug": "xomacito-1-4-8", "ver": "1.4.8", "kind": "Diseño", "date": "17 dic 2026", "tag": "v4.0.48",
        "title": "Aurora",
        "summary": "Estética Aurora, temas que se adaptan a tu imagen y un motor de descargas renovado.",
        "notes": [
            "<strong>Estética Aurora.</strong> Fondo negro limpio, superficies grafito, blanco como color principal, pestañas tipo píldora y tarjetas más redondeadas.",
            "<strong>Movimiento.</strong> Las páginas entran con un desenfoque de movimiento suave. Se apaga junto con las animaciones en Ajustes.",
            "<strong>Temas que se adaptan.</strong> Al poner una imagen de fondo, los botones, acentos y paneles toman sus colores. Se puede apagar y vuelve a los colores del tema al quitar la imagen.",
            "<strong>Cada tema con su paleta.</strong> Se acabó el degradado aleatorio: el fondo de cada tema usa sus propios colores.",
            "<strong>Apartado de temas rediseñado.</strong> Tarjetas con vista previa de cada tema y selector Oscuro / Claro / Sistema.",
            "<strong>Motor de descargas 2026.12.</strong> yt-dlp 2026.12.12 con EJS 0.9.0: arregla el error «This video is not available» en YouTube y Shorts.",
            "<strong>TikTok e Instagram sin falsos errores.</strong> A veces entregan el video unos píxeles más pequeño de lo anunciado (472×848 en vez de 480×862) y Xomacito daba la descarga por fallida. Ahora acepta esas diferencias mínimas y sigue rechazando una bajada real de calidad.",
            "<strong>Texto más nítido.</strong> Se corrigieron letras que se veían con signos raros en algunos equipos.",
            "<strong>LOVE</strong> deja de vivir dentro de Xomacito y continúa como un juego aparte.",
        ],
        "download": True,
    },
    {
        "slug": "xomacito-1-4-6", "ver": "1.4.6", "kind": "Corrección", "date": "25 oct 2026", "tag": "v4.0.46",
        "title": "Videos preparados para Premiere",
        "summary": "Preparación opcional para Premiere desde Descargar, Modo rápido y Biblioteca, con resolución y FPS conservados.",
        "notes": [
            "Elige Original · sin convertir o Premiere · alta calidad. Los videos compatibles pasan sin recodificarse; los demás se preparan como una copia y se conserva el original.",
            "Preparar para Premiere en Biblioteca permite tratar videos VP9 o AV1 ya descargados. La extensión MP4 por sí sola no garantiza compatibilidad.",
            "La conversión se puede cancelar y limita los hilos del codificador. El video SDR de 8 bits utiliza H.264; HDR, 10 bits o transparencia utiliza ProRes y necesita más espacio. La conversión no es sin pérdida.",
            "La cola contempla videos verticales y evita sustituir silenciosamente la calidad solicitada por otra de menor resolución.",
            "Xomacito Link 1.6.1 indica qué archivos necesitan preparación. La autoimportación no inicia conversiones por su cuenta.",
            "El instalador completo de Windows incluye los componentes necesarios para instalar, reinstalar o actualizar. Mac mantiene su descarga 1.2.9.",
        ],
    },
    {
        "slug": "xomacito-1-2", "ver": "1.2", "kind": "Función", "date": "06 sep 2026", "tag": "v4.0.19",
        "title": "Estudio, cajas y nueva temporada",
        "summary": "Estudio con comparador antes/después, gatos animados en el progreso y una economía virtual con cajas, ventas y aperturas más rápidas.",
        "notes": [
            "El Estudio reúne la vista previa, los ajustes y la salida. Compara el original y el fondo eliminado con un control deslizante.",
            "Un gato animado acompaña el progreso de Descargar, Cola y Estudio hasta completar el proceso.",
            "Personalización se divide en Cajas y Mis gatos. Cada gato tiene cantidad y valor de venta según su rareza.",
            "Cada 10 descargas válidas ganas $1.00 virtual. También hay un regalo diario y cajas con probabilidades visibles.",
            "Los gatos de la temporada anterior se convierten una sola vez en su valor virtual. Conservas tu saldo e historial y recibes un compañero inicial gratis. Las colecciones que solo existen en una PC se convierten al sincronizarse.",
            "El scoreboard inicia la Temporada 1 desde cero, conservando las descargas históricas. Las aperturas y ventas no suman puntos.",
            "Las ventas actualizan solo las tarjetas modificadas. La sincronización agrupa cambios y los efectos fuera de pantalla dejan de animarse.",
            "Omitir animación es una opción activable que se recuerda al cerrar y abrir Xomacito.",
            "Si ya tienes la app, usa Xomacito-1.2-Update-Light.exe: conserva tus componentes y modelos. Para una instalación nueva, elige el instalador completo.",
        ],
    },
    {
        "slug": "xomacito-1-1", "ver": "1.1", "kind": "Corrección", "date": "28 ago 2026", "tag": "v4.0.14",
        "title": "Arreglo de bugs de la versión 1.0",
        "summary": "El recortador muestra fotogramas reales a lo largo del video y permite desplazarse horizontalmente cuando se usa zoom.",
        "notes": ["Arreglo de bugs de la versión 1.0.",
                  "El recortador muestra fotogramas reales a lo largo del video y permite desplazarse horizontalmente cuando se usa zoom."],
    },
    {
        "slug": "xomacito-1-0", "ver": "1.0", "kind": "Lanzamiento", "date": "28 ago 2026", "tag": "v4.0.13",
        "title": "La edición para creadores",
        "summary": "Descargas, recortes y biblioteca de archivos reunidos en Xomacito 1.0.",
        "notes": [
            "La revisión interna 4.0.13 mantiene el nombre público Xomacito 1.0 y corrige errores de estabilidad.",
            "El recortador reproduce únicamente el fragmento seleccionado sin quedarse atrapado en bucles de audio o video.",
            "Zoom de hasta 16× en una fila independiente, con fotogramas, onda de audio, un cabezal desplazable y corchetes finos.",
            "La cola muestra miniaturas, permite elegir de cero al total y anuncia MP4 o su alternativa antes de descargar.",
            "La Biblioteca organiza recursos editoriales, muestra metadata y conserva el original al crear recortes.",
            "Strike es el tema inicial; Platino y las presentaciones míticas usan efectos oscuros, diferenciados y más cómodos.",
            "La guía espera a que terminen los anuncios y explica cada pestaña con texto legible.",
            "Las tiradas gastadas ya no reaparecen y la colección se conserva al iniciar sesión en otra computadora.",
            "Los modelos de IA descargados sobreviven las actualizaciones sin volver a descargarse.",
            "PERRO ZANE permanece completamente dentro de su marco circular.",
            "Gracias a Jorge, Xomas, Megas, Playera, Mensva, Zarking, Spike, BlackBull, Eduardito3d, Gako, Ale, Rykozio, Strike, Zane y Nuan.",
        ],
    },
]


def releases_index() -> str:
    items = []
    for i, r in enumerate(RELEASES):
        latest = '<small>Última</small>' if i == 0 else ""
        items.append(f"""<a class="card tl-item rv" style="--d:{i * 0.06:.2f}s" href="/actualizaciones/{r['slug']}">
  <span class="date">{r['date']}<br>{r['kind']}</span>
  <div><h2>Xomacito {r['ver']} · {r['title']}{latest}</h2><p>{r['summary']}</p></div>
  <span class="go">{ARROW}</span>
</a>""")
    return head("Novedades — Xomacito", "Historia y novedades de cada versión de Xomacito.", "/actualizaciones") + nav("novedades") + f"""
<main id="contenido" class="page wrap">
  <p class="kicker rv">Novedades</p>
  <h1 class="rv">Cada versión, <br>paso a paso.</h1>
  <p class="intro rv">Lo que cambió en Xomacito, desde la 1.0 hasta hoy. Si ya tienes la app, se actualiza sola.</p>
  <div class="timeline">{''.join(items)}</div>
</main>
""" + footer()


def release_page(r: dict) -> str:
    notes = "".join(f'<li class="rv" style="--d:{min(i, 6) * 0.05:.2f}s"><b>{i + 1:02d}</b><span>{n}</span></li>' for i, n in enumerate(r["notes"]))
    dl = ""
    if r.get("download"):
        dl = f'<a class="btn btn-primary" data-win href="{WIN_URL}">{WIN} Descargar {r["ver"]} para Windows <span class="arrow">{DOWN}</span></a>'
    return head(f"Xomacito {r['ver']} — {r['title']}", r["summary"], f"/actualizaciones/{r['slug']}") + nav("novedades") + f"""
<main id="contenido" class="page wrap">
  <a class="back rv" href="/actualizaciones">← Todas las novedades</a>
  <p class="kicker rv" style="margin-top:28px"><span class="dot"></span>{r['date']} · {r['kind']}</p>
  <h1 class="rv">Xomacito {r['ver']}<br>{r['title']}</h1>
  <p class="intro rv">{r['summary']}</p>
  <ul class="notes">{notes}</ul>
  <div class="cta rv">{dl}<a class="btn btn-glass" href="{REPO}/releases/tag/{r['tag']}">Ver en GitHub <span class="arrow">{ARROW}</span></a></div>
</main>
""" + footer()


def projects() -> str:
    return head("Otros proyectos de Strike — Xomacito", "Signal Plugin para Premiere Pro y WhatsApp Persona 5. Proyectos creados por Strike.", "/otros-proyectos") + nav("otros") + f"""
<main id="contenido" class="page wrap">
  <p class="kicker rv">Strike · Otros proyectos</p>
  <h1 class="rv">Más cosas <br>hechas a mano.</h1>
  <p class="intro rv">Herramientas y personalizaciones que Strike creó aparte de Xomacito.</p>
  <div class="project">
    <article class="card rv l">
      <div class="crt" aria-hidden="true">SIGNAL</div>
      <span class="tag">0.1 preliminar</span>
      <h3>Signal Plugin</h3>
      <p>Lleva la estética de cinta VHS y pantalla CRT a tus videos en Premiere Pro. Ocho presets y controles de ruido, color, distorsión, curvatura, líneas de escaneo y máscara RGB.</p>
      <div class="chips"><span>Premiere Pro</span><span>Windows x64</span><span>CPU</span><span>SDR</span></div>
      <div class="cta" style="justify-content:flex-start;margin-top:26px"><a class="btn btn-primary" href="/downloads/SignalPlugin-0.1-Windows-x64.zip">Descargar Signal Plugin <span class="arrow">{DOWN}</span></a></div>
      <p class="fine">ZIP de 1,81 MB con el instalador en español y las instrucciones. Extrae el ZIP, lee LEEME.txt y ejecuta SignalPlugin-Setup.exe. Versión preliminar: la exportación, Media Encoder y la validación visual en Premiere estable siguen pendientes. El instalador todavía no tiene firma digital.</p>
    </article>
    <article class="card rv r">
      <img class="art" src="/projects/persona5.png" alt="Icono rojo, blanco y negro de WhatsApp Persona 5" loading="lazy">
      <span class="tag">Windows</span>
      <h3>WhatsApp Persona 5</h3>
      <p>Un tema inspirado en Persona 5 para WhatsApp de escritorio: marcos de cómic, colores rojos y negros, sonidos y animaciones de mensajes.</p>
      <p>Las notificaciones con este estilo son opcionales. Puedes ocultarlas o ajustar los sonidos desde el menú del tema.</p>
      <div class="cta" style="justify-content:flex-start;margin-top:26px">
        <a class="btn btn-primary" href="https://github.com/Strike2911/Persona-5-Theme/releases/latest/download/WhatsApp-Persona5-Instalar.exe">Descargar para Windows <span class="arrow">{DOWN}</span></a>
        <a class="btn btn-glass" href="https://github.com/Strike2911/Persona-5-Theme">Ver proyecto <span class="arrow">{ARROW}</span></a>
      </div>
      <p class="fine">Requiere WhatsApp de escritorio en Windows de 64 bits. Proyecto no oficial.</p>
    </article>
  </div>
</main>
""" + footer()


def not_found() -> str:
    return head("Página no encontrada — Xomacito", "Esta página no existe.", "/404") + nav() + f"""
<main id="contenido" class="page wrap" style="min-height:70vh">
  <p class="kicker">Error 404</p>
  <h1>Este enlace <br>no lleva a nada.</h1>
  <p class="intro">Puede que la página se haya movido. Vuelve al inicio o mira las novedades.</p>
  <div class="cta"><a class="btn btn-primary" href="/">Ir al inicio <span class="arrow">{ARROW}</span></a><a class="btn btn-glass" href="/actualizaciones">Novedades</a></div>
</main>
""" + footer()


def main() -> None:
    (OUT / "actualizaciones").mkdir(parents=True, exist_ok=True)
    (OUT / "index.html").write_text(index(), encoding="utf-8")
    (OUT / "actualizaciones.html").write_text(releases_index(), encoding="utf-8")
    for r in RELEASES:
        (OUT / "actualizaciones" / f"{r['slug']}.html").write_text(release_page(r), encoding="utf-8")
    (OUT / "otros-proyectos.html").write_text(projects(), encoding="utf-8")
    (OUT / "404.html").write_text(not_found(), encoding="utf-8")
    print("ok")


if __name__ == "__main__":
    main()
