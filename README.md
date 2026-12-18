# xomacito.com

Sitio estático de Xomacito, servido por el Worker `xomacito-web` de Cloudflare.

- `build.py` genera las páginas HTML en `public/` (`python build.py`).
- `public/` es lo que se publica. `wrangler.jsonc` configura el Worker y sus rutas.
- `legacy-assets.txt` lista archivos del sitio anterior que se copian a `public/` con la acción *Copiar archivos del sitio anterior*.
- El botón de Windows se actualiza solo con la última versión publicada en GitHub Releases.

Despliegue: Cloudflare Workers Builds publica cada push a la rama `web` (`npx wrangler deploy`).

Conectado a Cloudflare Workers Builds el 2026-12-17.
