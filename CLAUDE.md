# mobile-platform-fighter

A mobile-first platform fighter prototype in Godot 4.6 (GDScript, GL Compatibility renderer). Smash-style rules: percent damage, knockback that grows with percent, blast zones, stocks. The goal of this prototype is a **functionally sound game**: movement, frame data, hits and touch controls that feel right. There is no drawn art. Fighters are rigs of flat polygons whose limbs are their own hitboxes.

Read these before working:
- `docs/design.md`: the game design (controls, fighters, combat rules, style).
- `docs/architecture.md`: how the code is organised and the rules it follows.
- `docs/phone-testing.md`: the web export and how Josiah tests on his Android phone.
- `docs/log.md`: session history, newest first.

## Working rules

1. **Game logic owns timing; visuals follow.** All gameplay runs in `_physics_process` at 60 ticks per second and is counted in frames. Nothing that affects the outcome of a match is driven by `_process`, wall-clock time or animation callbacks.
2. **Data over code.** Moves, fighters and input tuning are `Resource` files (`.tres`) under `data/`. Tuning a jab means editing a `.tres`, not a script.
3. **Polygon limbs are the hitboxes.** Each limb's polygon is defined once and feeds both its `Polygon2D` and its collision shape. Never draw a separate hitbox shape that can drift from the visual.
4. **Input goes through intents.** Fighters only ever read `FighterIntent` objects. Touch, keyboard and gamepad are interchangeable sources. A fighter script never calls `Input` or reads touch events.
5. **Web-safe only.** GDScript only (no C#), Compatibility renderer, no threads, no GDExtensions. Everything must run in the single-threaded web export on a phone browser.
6. **Verify before calling something done.** After changes, run the project headless to catch script errors (see Commands). For gameplay changes, also say what Josiah should check on the phone, since feel can only be judged by playing.
7. **Keep docs current.** `docs/design.md`, `docs/architecture.md` and this file describe the current state completely, as if written fresh today. When something changes, rewrite the affected section; don't annotate it. Session history and the reasons behind changes go in `docs/log.md` (newest first, dated, a few lines per session).
8. **Small, playable steps.** Each milestone ends with something Josiah can play on his phone. Commit at each working step with a clear message.

## Commands

Godot runs on Josiah's Windows laptop. The first time you need it, find the Godot 4.6 executable (ask Josiah if it isn't on `PATH`) and write its path here.

- Godot executable: `C:/Users/ZebrA/Apps/godot/Godot_v4.6-stable_win64_console.exe` (use the `_console` build from the shell so output is printed; `godot` below means this path).
- Check scripts and scenes load: `godot --headless --path . --quit-after 120`. A clean run prints no `SCRIPT ERROR` or `ERROR:` lines.
- Export the web build: `godot --headless --path . --export-release "Web" build/web/index.html` (needs the 4.6 export templates installed and the "Web" preset in `export_presets.cfg`).
- Serve locally for the phone: see `docs/phone-testing.md`.

## Current milestone

**Milestone 2: rig and jab.** Built and waiting on Josiah's phone test: the polygon rig (`Limb`, `Rig`), `MoveData` and `MoveRunner`, the jab (3/2/12, jab into jab from frame 8), polygon hit detection against a training dummy, hitstop, tinting, the debug overlay, and a temporary attack button (J on the keyboard). Milestones 0 and 1 are done. Pushes to `main` deploy to https://josiaheakle.github.io/mobile-platform-fighter/. The repo is github.com/josiaheakle/mobile-platform-fighter.

The 4.6 export templates are not installed on the laptop yet (Editor → Manage Export Templates), so local web exports don't work until they are.

Milestones (details in `docs/architecture.md` → Build order):
0. Pipeline: git repo, GitHub remote, web export preset, custom HTML shell, GitHub Pages deploy, a hello-world scene that responds to touch, running on Josiah's phone.
1. Movement on a flat stage with one-way platforms.
2. One polygon fighter with the jab: frame data, limb hitboxes, hitstop, debug overlay.
3. Damage, knockback, hitstun, blast zones, stocks, training dummy.
4. Touch controls: joystick, attack button with drag directions, swipe actions.
5. Full move list (5 attacks + up/forward specials, grab, shield) on the ground and in the air.
6. Second fighter and the neon stage and HUD style.

Update this section whenever a milestone is finished.
