# Session log

Newest first. A few lines per session: what changed, what was decided and why, what to check next.

## 2026-11-28 (milestone 1 planning)
- Milestone 0 is done: Josiah tested the touch test on his phone from the Pages URL.
- Decided for milestone 1:
  - Dash is a quick joystick flick; a gentle push walks. On the keyboard, a double-tap dashes.
  - Air movement is just air speed, nothing more for now.
  - One stage, and the camera stays fixed.

## 2026-11-28 (milestone 0)
- Added project settings, the touch-test `main.tscn`, `web/shell.html`, the "Web" export preset and `.github/workflows/web.yml`. Ran `git init` and made the first commit.
- `web/shell.html` is Godot 4.6's own default shell (`misc/dist/html/full-size.html`) with the touch CSS, viewport meta and tap-to-start overlay added.
- PWA cross-origin isolation is off: the single-threaded build doesn't need it, and it avoids a service-worker reload on first load.
- The headless check is clean. A local export isn't verified, because the export templates aren't installed on the laptop. The first real export happens in CI.
- Repo: github.com/josiaheakle/mobile-platform-fighter (public, because Pages on a free account needs it).
- The first CI export failed with an empty "configuration errors" message. The cause was the Web preset's mobile texture compression without *Import ETC2 ASTC* in project settings, which is now on.
- The first deploy was blocked because the `github-pages` environment's branch policy said `master`: Pages had been enabled before the first push. It now allows `main`.
- Pages is live at https://josiaheakle.github.io/mobile-platform-fighter/.
- Next: Josiah checks the touch test on the phone.

## 2026-11-28
- Project created in Godot 4.6 (GL Compatibility).
- Wrote `CLAUDE.md` and `docs/` (design, architecture, phone testing) from a design session in claude.ai.
- Decided:
  - Web export as the phone-testing path.
  - Polygon limbs are the hitboxes.
  - Controls: joystick, one directional attack button, four swipes (back grab, down shield, up/forward specials); no smash attacks.
  - Neon synthwave style.
- Next: milestone 0 (pipeline).
