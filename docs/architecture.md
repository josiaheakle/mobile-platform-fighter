# Architecture

## Project settings
- Godot 4.6, GL Compatibility renderer, GDScript only.
- Physics ticks per second: 60, Max Physics Steps per Frame: 8.
- Physics interpolation on (Project Settings → Physics → Common), so movement renders smoothly on phones whose screens aren't exactly 60 Hz.
- Display: 1280×720 base, stretch mode `canvas_items`, aspect `expand`, landscape orientation.
- Input Devices → Pointing → *Emulate Touch From Mouse* on, so touch controls work with the mouse on the laptop.
- Rendering → Textures → *Import ETC2 ASTC* on. The Web preset compresses textures for mobile, and export refuses to run without this setting.
- The 3D physics engine setting is irrelevant (the game is 2D).

## Folder layout

```
res://
  scenes/
    main.tscn               match scene: stage, fighters, camera, HUD, touch controls
                            (for now: the milestone 0 touch test, scripts/ui/touch_test.gd)
    stages/                 stage scenes (platforms, blast-zone bounds, spawn points)
    fighters/               one scene per fighter rig
  scripts/
    core/                   match flow, game rules, tuning globals, hitstop, camera
    fighter/                fighter.gd, state machine and states, move runner, rig helpers
    input/                  FighterIntent, intent sources (touch, keyboard, gamepad, dummy)
    ui/                     HUD, touch controls, debug overlay
  data/
    moves/<fighter>/        one MoveData .tres per move
    fighters/               one FighterData .tres per fighter
    tuning/                 InputTuning and CombatTuning .tres
  assets/                   fonts, sounds, CREDITS.md
  web/                      custom HTML shell for the web export
  docs/
.github/workflows/web.yml   export and deploy to GitHub Pages
```

## Core types

- **`FighterIntent`** (RefCounted), written once per tick by an intent source:
  - `move: Vector2` (joystick, -1..1)
  - `jump_pressed`
  - `attack: Dir` and `special: Dir`, each `NONE | NEUTRAL | UP | DOWN | FORWARD | BACK`, pressed this tick
  - `shield_held`, `grab_pressed`
  - Directions are resolved to FORWARD/BACK by the source, using the fighter's facing.

  Every intent source keeps a small input buffer (default 5 frames) so an attack pressed just before landing or recovery still comes out.
- **Intent sources:**
  - `TouchIntentSource`: joystick, attack button and swipe area.
  - `KeyboardIntentSource`
  - `GamepadIntentSource`
  - `DummyIntentSource`: scripted behavior (stand, shield, jump, attack on timers) for testing.

  Each fighter is assigned one source at match start.
- **`MoveData`** (Resource):
  - `startup`, `active`, `recovery` frames
  - `hit_limbs: Array[StringName]`, `hitbox_scale`
  - `damage`, `base_knockback`, `knockback_growth`, `angle_degrees`
  - `hitstun_multiplier` override, `cancel_window` (frames where another move may be input)
  - `animation: StringName` (the `AnimationPlayer` animation to play)
  - Optional movement during the move (`velocity_curve` or fixed impulse)
  - `landing_lag` for aerials
- **`FighterData`** (Resource): name, color, weight, walk/run speed, jump heights, air speed, gravity, fall speed, fast-fall speed, the move table (a `MoveData` per action), and the rig scene.
- **`InputTuning` / `CombatTuning`** (Resource): every threshold and global constant (drag threshold, swipe min distance and max duration, buffer frames, hitstop formula, hitstun multiplier, launch speed scale, shield values).

## Fighter

- `Fighter` extends `CharacterBody2D`. It is moved by its own velocity math in `_physics_process`, never by the physics engine pushing it around.
- An explicit state machine with one script per state: `Idle`, `Walk`, `Run`, `JumpSquat`, `Airborne`, `Land`, `Attack`, `Hitstun`, `Shield`, `ShieldStun`, `ShieldBreak`, `Roll`, `AirDodge`, `Grab`, `Grabbed`, `Throw`, `Ledge`, `Respawn`. A state owns its transitions, and transitions happen only inside the tick.
- `MoveRunner` plays a `MoveData`. It counts frames, enables hit limbs during active frames, applies the move's movement and reports when the move ends or can be cancelled.
- One-way platforms use the `one_way_collision` property on their collision shapes. Dropping through temporarily removes the platform layer from the fighter's collision mask.

## Rig and hitboxes

- The rig is a tree of `Node2D` pivots. Each limb is a `Limb` node (script) with a `PackedVector2Array` polygon. On ready it creates a child `Polygon2D` (visual) and a `ConvexPolygonShape2D`/`CollisionPolygon2D`-equivalent shape from the same points, so they can't differ.
- The `AnimationPlayer` uses callback mode **Physics** and is advanced manually by the fighter each tick (`advance(1.0 / 60.0)`) so limb poses are in lockstep with frame data, including freezing during hitstop.
- **Hit detection** runs once per tick after all fighters have moved and posed. For each active hit limb, query `PhysicsDirectSpaceState2D.intersect_shape` with the limb's (scaled) shape and transform against other fighters' hurtbox limbs. Don't rely on `Area2D` overlap signals, which lag a tick behind.
- Hits are resolved in a fixed order (by player index) so results are the same every time.
- Limb tinting (startup, active, recovery, hurt) is set from the move phase each tick.

## Collision layers
1. World (solid stage)
2. Platforms (one-way)
3. Hurtboxes (limbs)
4. Hitboxes (query only)
5. Blast zone

## Match flow
`Match` (in `scripts/core/`) owns the tick order, spawning and respawning, stocks, blast-zone checks, hitstop (a global freeze counter that pauses fighters and their animation), the timer, and win detection. It runs in this order each tick:
1. Read intents.
2. Fighters update state and move.
3. Pose the rigs.
4. Detect and apply hits.
5. Blast zones.
6. Camera and HUD.

## Camera
A `Camera2D` that frames all living fighters with padding, smoothed, clamped to the stage's camera bounds. Screen shake comes from `CombatTuning` and is scaled by knockback.

## Debug overlay
Toggled with a key and a small on-screen button. It shows, per fighter: state name, move and frame (e.g. `ftilt 5/3/12 · frame 6`), velocity, percent, and the current intent. It also has an FPS counter and draws active hitboxes and hurtboxes. Build it in milestone 2 and keep it working.

## Build order

0. **Pipeline:**
   - `git init`, a `.gitignore` that also ignores `build/`, and a first commit.
   - Josiah creates the GitHub repo and adds it as `origin`.
   - Add the "Web" export preset (single-threaded, which is the default) pointing at the custom shell in `web/`.
   - Add a GitHub Actions workflow that downloads Godot 4.6 and its export templates, exports the Web preset and deploys to GitHub Pages.
   - A hello-world `main.tscn` that shows touch points and FPS.
   - Done when Josiah opens the Pages URL on his phone and sees his touches.
1. **Movement:** one flat stage with two one-way platforms and a fixed camera. A placeholder rectangle fighter with walk, dash into run (quick joystick flick, or double-tap on the keyboard), jump (short hop vs full hop by hold length), double jump, fast-fall and drop-through. Air movement is just the fighter's air speed. Driven by the keyboard source and a temporary on-screen joystick.
2. **Rig and jab:** the polygon rig, `Limb`, `MoveRunner`, `MoveData` for the jab, hit detection against the training dummy, hitstop, tinting, and the debug overlay.
3. **Damage and stocks:** percent, knockback, hitstun, blast zones, respawn, stocks, HUD percent cards, and the `DummyIntentSource`.
4. **Touch controls:** the full `TouchIntentSource` (joystick, attack drag button, swipe area, shield hold), tuning values in `InputTuning`, and a touch debug view showing the gesture recognizer's readings.
5. **Full move list:** 5 ground attacks, 5 aerials, up and forward specials, shield with roll and air dodge, grab and throws, ledges.
6. **Second fighter and style:** a heavier second fighter, plus the neon stage, HUD, hit effects, pop-up text and sound.
