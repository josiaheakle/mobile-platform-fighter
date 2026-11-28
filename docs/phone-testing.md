# Phone testing

Josiah tests on an Android phone through the **web export**. The game runs in the phone's browser (Chrome) from a URL. Native Android builds are only for occasional comparisons of touch latency.

## Web export settings
- Preset name: `Web`. Export path: `build/web/index.html`.
- Thread support off. This single-threaded export is the default, and it needs no special server headers.
- Custom HTML shell: `web/shell.html`, based on Godot's default shell, with:
  - `touch-action: none`, `overscroll-behavior: none` and `user-select: none` on `html`, `body` and the canvas, so the browser doesn't steal swipes (pull-to-refresh, scrolling, text selection).
  - A viewport meta tag with `width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no`.
  - A "tap to start" overlay that requests fullscreen and landscape orientation lock on the first tap. Both are best effort: if the browser refuses, the game keeps running. The overlay shows the build ID (the short commit hash, or `dev` for a local export), so Josiah can check which build he is running against `git log`.
  - A stale-build check: on load, the page fetches `version.txt` uncached and reloads once if it names a different build.
- Progressive Web App off. Its service worker serves the cached build first and only switches to a new one after every tab is closed, which breaks the push-and-refresh loop. Turn it back on only with an update flow that reloads into new builds.

## Caching
GitHub Pages sends `Cache-Control: max-age=600`, so browsers may reuse files for 10 minutes. The workflow's "Stamp build" step makes sure a phone never runs a stale build:
- `index.pck` is renamed `index-<commit>.pck` and `index.html` points at it (`mainPack`), so a new build is always a new URL.
- `index.html` gets the build ID, and `version.txt` holds it, for the stale-build check above.
- `index.service.worker.js` is `web/unregister.service.worker.js`, which deletes the caches and unregisters the service worker that builds before 2026-11-28's caching fix installed.

The engine files (`index.js`, `index.wasm`) only change with the Godot version, so caching them is harmless.

## Option A: GitHub Pages (main loop)
`.github/workflows/web.yml`, which runs on every push to `main`:
1. Download the Godot 4.6 Linux editor (run with `--headless`) and the matching export templates from the official `godotengine/godot` GitHub releases, and install the templates where Godot expects them (`~/.local/share/godot/export_templates/<version>/`).
   The download is cached between runs.
2. `godot --headless --path . --import`, then `godot --headless --path . --export-release "Web" build/web/index.html`
3. Stamp the build (see Caching).
4. Upload `build/web` with `actions/upload-pages-artifact`, then deploy with `actions/deploy-pages`.

Pages is set to deploy from GitHub Actions. Josiah keeps the Pages URL open on his phone: push, wait for the workflow (about a minute), refresh, and check the build ID on the start overlay.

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
