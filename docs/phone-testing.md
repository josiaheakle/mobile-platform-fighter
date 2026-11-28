# Phone testing

Josiah tests on an Android phone through the **web export**. The game runs in the phone's browser (Chrome) from a URL. Native Android builds are only for occasional comparisons of touch latency.

## Web export settings
- Preset name: `Web`. Export path: `build/web/index.html`.
- Thread support off. This single-threaded export is the default, and it needs no special server headers.
- Custom HTML shell: `web/shell.html`, based on Godot's default shell, with:
  - `touch-action: none`, `overscroll-behavior: none` and `user-select: none` on `html`, `body` and the canvas, so the browser doesn't steal swipes (pull-to-refresh, scrolling, text selection).
  - A viewport meta tag with `width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no`.
  - A "tap to start" overlay that requests fullscreen and landscape orientation lock on the first tap. Both are best effort: if the browser refuses, the game keeps running.
- Progressive Web App enabled (fullscreen display, landscape orientation), so the game can be added to the phone's home screen and launched fullscreen. Cross-origin isolation headers off, since the single-threaded build doesn't need them.
- The PWA's service worker caches the build. If a new deploy doesn't show up after one refresh, refresh again.

## Option A: GitHub Pages (main loop)
`.github/workflows/web.yml`, which runs on every push to `main`:
1. Download the Godot 4.6 Linux editor (run with `--headless`) and the matching export templates from the official `godotengine/godot` GitHub releases, and install the templates where Godot expects them (`~/.local/share/godot/export_templates/<version>/`).
   The download is cached between runs.
2. `godot --headless --path . --import`, then `godot --headless --path . --export-release "Web" build/web/index.html`
3. Upload `build/web` with `actions/upload-pages-artifact`, then deploy with `actions/deploy-pages`.

Josiah enables Pages in the repo settings (Source: GitHub Actions). He keeps the Pages URL open on his phone: push, wait for the workflow (about a minute), refresh.

The URL: https://josiaheakle.github.io/mobile-platform-fighter/

## Option B: Local network (fastest iteration)
1. Export the web build locally (see `CLAUDE.md` → Commands).
2. Serve it on the home network: `python -m http.server 8060 --bind 0.0.0.0 --directory build/web`.
3. On the phone (same Wi-Fi), open `http://<laptop-LAN-IP>:8060`. Find the IP with `ipconfig`.
4. If Windows Firewall blocks it, allow Python on private networks.

Plain HTTP on a LAN IP works because the export is single-threaded. Fullscreen and orientation lock may behave differently than on HTTPS.

## Debugging on the phone
- Use the in-game debug overlay (see `docs/architecture.md`).
- For browser-level errors, enable USB debugging on the phone, connect it to the laptop, and open `chrome://inspect` in desktop Chrome to see the page's console.

## Native Android (occasional)
To compare touch latency: install the Android SDK and JDK as the Godot 4.6 docs describe, add an Android export preset, enable USB debugging, and use the editor's one-click deploy. This is not part of the regular loop.

## What to check on the phone after a change
Each change that touches gameplay or input ends with a short checklist in the reply, like "jab comes out on tap, drag up gives up-tilt, swipe down holds shield". Josiah runs it on the phone and reports back.
