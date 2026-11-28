# Session log

Newest first. A few lines per session: what changed, what was decided and why, what to check next.

## 2026-11-28 (milestone 2 build)
- Built the polygon rig, `MoveData`/`MoveRunner`, the `Attack` state, the jab, hit detection, hitstop, tinting, the debug overlay, a temporary attack button (J on the keyboard) and a training dummy (a second fighter with no input).
- Decided: hit detection intersects limb polygons with `Geometry2D` instead of physics shape queries. That avoids any lag from physics-server syncing, and the limb polygon stays the one definition. Limbs draw themselves with `_draw()` instead of a child `Polygon2D`. The rig is posed by seeking the `AnimationPlayer` to `frame / 60` each tick instead of advancing it.
- Jab: 3/2/12, 3 damage (4 frames hitstop), front forearm and fist, can be repeated from frame 8. Josiah agreed to these defaults.
- Spawns moved into the gap between the platforms (590 and 690): at 540, P1 spawned onto the left platform.
- Headless tests passed: the hit lands on frame 4, once per jab, with 4 frames of hitstop; repeated jabs keep hitting; an attack buffered in landing lag comes out; a jab from 100 px whiffs. The movement and flick tests still pass. Screenshots confirmed the pose and tint.
- The fighters are small on screen (96 px of 720). A camera zoom may be needed when the camera work happens.
- Next: Josiah tests on the phone.

## 2026-11-28 (milestone 1 done)
- Josiah tested movement on the phone: "pretty good", moving on.
- The readout's buffer counters always showed 0. Presses are consumed the tick they arrive, so the buffer only holds a press that is waiting. The readout now also shows how long ago each press arrived.
- Next: milestone 2 (rig and jab).

## 2026-11-28 (stale builds on the phone)
- The phone kept showing the milestone 0 build after milestone 1 deployed. Godot's PWA service worker serves the cache first and only switches after all tabs close. On top of that, Pages lets browsers cache for 10 minutes.
- Turned the PWA off (no home-screen install for now) and added a "Stamp build" CI step: a per-commit pack name, a build ID on the start overlay, a `version.txt` reload check, and a self-removing service worker to clear the old one off the phone.

## 2026-11-28 (milestone 1 build)
- Built movement: `Match` tick order, `Fighter` with a state machine (`Idle`, `Walk`, `Run`, `JumpSquat`, `Airborne`, `Land`), `FighterIntent` with a press buffer, keyboard and touch sources, a floating `VirtualJoystick`, `Slab` stage pieces, `FighterData` and `InputTuning` resources, and a temporary debug label.
- Starting numbers: walk 300, run 560, air 360 px/s; gravity 3000; full hop 220, short hop 100, double jump 200 px; jump squat 4 frames; landing 4 frames. Hops come out about 5% higher than set (per-frame integration).
- A headless scripted test (kept outside the repo) passed: walk, dash, both hop heights, double jump, fast-fall, standing on, dropping through and jumping up through platforms, walking off the edge, the out-of-bounds reset, and the joystick flick detection.
- Short hop needs releasing jump within the 4-frame jump squat, which may be hard by flick. If so, the fix is tuning or a different short-hop rule.
- Next: Josiah tests on the phone.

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
