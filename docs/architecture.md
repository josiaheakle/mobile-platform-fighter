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
    stages/                 stage scenes (platforms, blast-zone bounds, spawn points)
    fighters/               one scene per fighter rig
  scripts/
    core/                   match flow, game rules, tuning globals, hitstop, camera
    stage/                  stage pieces (Slab)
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

- **`FighterIntent`** (RefCounted), written once per tick by the fighter's intent sources:
  - `move: Vector2` (joystick, -1..1, +y down, deadzone already applied)
  - `jump` (buffered press) and `jump_held` (decides full hop vs short hop)
  - `dash` (buffered press with a world direction): a quick sideways flick, or a keyboard double-tap
  - `fast_fall` (buffered press) and `down_held` (drop through platforms)
  - `attack` (buffered press with a `Dir`: `NONE | NEUTRAL | UP | DOWN | FORWARD | BACK`). Sources only send `NEUTRAL` until the directional attacks exist.
  - `attack: Dir` and `special: Dir`, each `NONE | NEUTRAL | UP | DOWN | FORWARD | BACK`, pressed this tick
  - `shield_held`, `grab_pressed`
  - Directions are resolved to FORWARD/BACK by the source, using the fighter's facing.

  Presses are buffered inside the intent (`InputTuning.buffer_frames`, default 5) so a press made just before landing or recovery still comes out. Sources call `press_*()`, the fighter calls `consume_*()`, and `begin_tick()` ages the buffer and clears held values. During hitstop the buffer doesn't age. Special, shield and grab fields arrive with the milestones that use them.
- **Intent sources** (`IntentSource` nodes, `write(intent, facing)` once per tick):
  - `TouchIntentSource`: joystick (flick detection: the stick goes from the deadzone past `flick_threshold` within `flick_frames`) and, for now, a temporary `AttackButton` at the bottom right that sends a neutral attack on touch down. Milestone 4 replaces it with the drag-direction button and adds the swipe area. The `VirtualJoystick` control only records the raw stick; it floats, centring where the finger lands on the left half.
  - `KeyboardIntentSource` (J = neutral attack for now)
  - `GamepadIntentSource`
  - `DummyIntentSource`: scripted behavior (stand, shield, jump, attack on timers) for testing.

  A fighter can have several sources writing the same intent (keyboard and touch together on the laptop). The strongest stick wins and presses add up. In the match scene, fighters are the children of `Fighters`, and each fighter's sources are the children of the node with the same name under `Input`. A fighter with no sources stands still (the training dummy, until `DummyIntentSource` exists).
- **`MoveData`** (Resource), one `.tres` per move under `data/moves/<fighter>/`:
  - `startup`, `active`, `recovery` frames. Frames count from 1 on the tick the move starts.
  - `hit_limbs: Array[StringName]` (limb node names in the rig), `hitbox_scale`
  - `damage`
  - `cancel_from`: from this frame on, pressing attack again restarts the move (jab into jab). 0 = never.
  - `animation: StringName` (the rig's `AnimationPlayer` animation; its frame n is at time n / 60)
  - Planned: `base_knockback`, `knockback_growth`, `angle_degrees`, `hitstun_multiplier` (milestone 3); movement during the move and `landing_lag` for aerials (milestone 5).
- **`FighterData`** (Resource): name, walk/run speed, traction, air speed, gravity, fall and fast-fall speed, jump squat frames, full hop / short hop / double jump heights, air jumps, landing frames, platform drop frames. `moves`: move name → `MoveData` (just `jab` so far). Later: weight. The rig is part of the fighter's scene (`scenes/fighters/<fighter>.tscn` instances `<fighter>_rig.tscn`). Distances are px, speeds px/s, durations frames. The player color belongs to the player (`Fighter.player_color`), not the fighter.
- **`InputTuning` / `CombatTuning`** (Resource, `data/tuning/`): every threshold and global constant. Built so far: buffer frames, joystick and flick values, attack button radius, double-tap window; hitstop base and per-damage. Planned: drag threshold, swipe distance and duration, hitstun multiplier, launch speed scale, shield values.

## Fighter

- `Fighter` extends `CharacterBody2D`. It is moved by its own velocity math in `_physics_process`, never by the physics engine pushing it around.
- `Match` calls `Fighter.tick()` and then `Fighter.pose()` once per tick. In `tick()`: the state's `tick()` sets velocity, then `move_and_slide()`, then floor contact is updated (landing restores air jumps), then the state's `after_move()` handles leaving or reaching the ground.
- An explicit state machine with one script per state in `scripts/fighter/states/` (`FighterState` base, `GroundState` for shared ground options: jump, drop through, dash). Built: `Idle`, `Walk`, `Run`, `JumpSquat`, `Airborne`, `Land`, `Attack` (grounded moves; the fighter slides to a stop). States have `enter`, `tick`, `after_move` and `exit`. Planned: `Hitstun`, `Shield`, `ShieldStun`, `ShieldBreak`, `Roll`, `AirDodge`, `Grab`, `Grabbed`, `Throw`, `Ledge`, `Respawn`. A state owns its transitions, and transitions happen only inside the tick.
- `MoveRunner` plays a `MoveData`. It counts frames, reports the phase (startup, active, recovery), whether the move can be cancelled and when it ends, and remembers which targets this use of the move has hit.
- Movement rules: walk speed follows the stick; a dash goes straight to run speed and running continues while the stick is held that way. Ground speed changes at `traction`. In the air, with the stick held, horizontal speed is stick × `air_speed`; without it, momentum carries, capped at `air_speed`. Jump squat ends in a full hop if jump is still held, otherwise a short hop. Fast-fall works only once falling.
- Stages are built from `Slab` nodes (`scripts/stage/slab.gd`): one `size` feeds both the collision rectangle and the drawing, origin at the top centre. One-way slabs set `one_way_collision` and sit on the platform layer. Dropping through temporarily removes the platform layer from the fighter's collision mask (`platform_drop_frames`).
- Until blast zones exist, `Match` sends a fighter that leaves `RESET_BOUNDS` back to the stage's `Spawn` marker.

## Rig and hitboxes

- The rig (`Rig`, `scripts/fighter/rig.gd`) is a tree of `Node2D` pivots with the origin at the feet: `Hips` → `Torso`, `Chest` (→ `Neck` → `Head`, `ShoulderFront/Back` → `UpperArm` → `Elbow` → `Forearm` → `Wrist` → `Fist`), `HipFront/Back` → `Thigh` → `Knee` → `Shin` → `Ankle` → `Foot`. Limb names end in `Front` or `Back`; back limbs sit behind the torso (`z_index` -1) and are darker (`shade` 0.6). The whole rig flips with `scale.x = facing`.
- Each limb is a `Limb` node (`scripts/fighter/limb.gd`, `@tool`) with one convex `polygon`. `_draw()` fills that polygon, and hit detection uses the same polygon through `global_polygon()`, so what you see is exactly what hits and gets hit.
- The `AnimationPlayer` has its process callback set to Manual. Each tick `Fighter.pose()` seeks it to the move's exact frame (`frame / 60` seconds), or to the `idle` pose when no move is playing. Poses are therefore always in lockstep with frame data, and they freeze during hitstop because nothing advances.
- **Hit detection** runs in `Match` once per tick after all fighters have moved and posed. Each active hit limb (scaled about its centre by `hitbox_scale`) is intersected with every limb of every other fighter using `Geometry2D.intersect_polygons`. No physics bodies or `Area2D` signals are involved, so there is no one-tick lag and no dependence on when the physics server syncs.
- Hits are resolved in a fixed order (fighter order in the scene) so results are the same every time. A hit puts the target in the move's hit list, calls `Fighter.take_hit()` and sets the global hitstop.
- Tinting is set in `pose()` from the move phase: hit limbs blend toward orange through startup, flash white while active and darken in recovery. A hit fighter flashes red for the hitstop.
- The `CharacterBody2D`'s rectangle (`body_size`) only collides with the stage. It never hits or gets hit.
- The rig scene was first generated by a script; edit it in the Godot editor from now on.

## Collision layers
1. World (solid stage)
2. Platforms (one-way)
3. Hurtboxes, 4. Hitboxes: named but unused, since hits are polygon tests on limbs (see Rig and hitboxes)
5. Blast zone (planned)

## Match flow
`Match` (`scripts/core/match.gd`) owns the tick order, spawning, hit detection and hitstop: a global freeze counter (`hitstop`, frames left) set to `CombatTuning.hitstop_frames(damage)` on a hit. While it is above 0, intents are still read but fighters don't tick or pose. Fighter n spawns at the stage's `Spawn<n>` marker. Later it also owns respawning, stocks, blast zones, the timer and win detection. It runs in this order each tick:
1. Read intents (buffers don't age during hitstop).
2. Hitstop: if frozen, count down and stop here.
3. Fighters update state and move.
4. Pose the rigs.
5. Detect and apply hits.
6. Out of bounds (later: blast zones).
7. Camera and HUD (later).

## Camera
For now the camera is fixed on the 1280×720 stage area. Later: a `Camera2D` that frames all living fighters with padding, smoothed, clamped to the stage's camera bounds. Screen shake comes from `CombatTuning` and is scaled by knockback.

## Debug overlay
`DebugOverlay` (`scripts/ui/debug_overlay.gd`), toggled with F3 or the DEBUG button at the top right, on by default. It shows FPS and hitstop, and per fighter: state and frame, the move and its frame (e.g. `jab 3/2/12 · frame 4 (active)`), velocity, floor and platform contact, air jumps, fast-fall, hits taken (percent from milestone 3), and the intent (stick, held values, how long ago each press arrived, what is waiting in the buffer). It draws every limb's outline (hurtboxes, yellow), active hitboxes (red) and the environment box (blue), at the game's tick positions. Keep it working as features are added.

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
