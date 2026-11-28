# Game design

## Pitch
A simple, mobile-first platform fighter for 2–4 players (the prototype is 1 player against a training dummy, then local 2-player with keyboard and gamepad). Fighters knock each other off a floating neon stage. Damage is a percent that grows with every hit, and the higher it is, the farther you fly. Each player has a set number of stocks (lives).

## Controls (touch)

Left side of the screen: a **virtual joystick**. It handles walking (push sideways), dashing into a run (quick flick sideways), jumping (flick up), fast-fall (flick down in the air) and dropping through platforms (hold down on a platform).

Right side of the screen:

- **Attack button**, which you can drag for direction.
  - Tap = **neutral attack**.
  - Drag up / down / forward / back past a threshold = **up / down / forward / back attack**. Directions snap to 4 ways. "Forward" and "back" are relative to the way the fighter is facing.
  - The same five inputs in the air are the five **aerials**.
  - The attack fires as soon as a drag passes the threshold. A tap fires on release if no threshold was passed. Both thresholds are tunable.
- **Swipe area**: the rest of the right half of the screen, outside the attack button. A swipe there is:
  - **Back** = grab (relative to facing)
  - **Down** = shield. The shield stays up while the finger stays down after the swipe and drops on release.
  - **Up** = up special (recovery move)
  - **Forward** = forward special
  - A swipe needs a minimum distance and a maximum duration (tunable) so a resting thumb doesn't trigger it.

There are no smash attacks. Each fighter's moves are a mix of strong tilts and neutrals (kill moves at high percent) and fast combo starters.

Until milestone 4, a temporary attack button at the bottom right does a neutral attack on touch down.

**Other input sources** produce the same actions:
- Keyboard: A/D move (double-tap to dash), W or Space jump, S down; J attack (with the direction held), K special, L shield, I grab.
- Gamepad: left stick, A jump, X attack, B special, right trigger shield, right bumper grab.

## Open questions (decide by playing)
- Is "back" for grab confusing right after turning around? An alternative is grab = swipe toward the opponent.
- Where exactly does the swipe area end, and does the attack button need a dead ring around it?
- Is the drag threshold for directional attacks the right size on a phone screen?
- Neutral special and down special are unused for now (down swipe is shield).

## Combat rules

- **Frame data** per move: startup, active and recovery frames. Moves can't be cancelled except where a move's data says so (for example, jab into jab).
- **Hitboxes** are the fighter's limb polygons, active only during the move's active frames. They can be scaled per move (for example 1.1×).
- **Hurtboxes** are all limbs, always.
- A move hits each target at most once per use, unless its data defines multiple hit windows.
- **Damage** adds to the target's percent.
- **Knockback** uses a simplified Smash formula:
  `knockback = base + growth × (target_percent_after_hit / 10) × (100 / (target_weight + 100)) × 10`
  It launches at the move's angle (flipped by facing). Launch speed and gravity during launch are tunable globals.
- **Hitstun** frames = `knockback × 0.4` (tunable). The target can't act during hitstun.
- **Hitstop:** on hit, both fighters freeze for `3 + damage / 3` frames (tunable).
- **Shield** blocks hits and has health that drains while held and when hit, then regenerates. If it breaks, the fighter is stunned. Shield + joystick direction = roll on the ground, air dodge in the air.
- **Grab** has a short range in front of the fighter. A grabbed opponent can be thrown in the joystick direction. Each fighter has 4 throws (forward, back, up, down) defined as moves.
- **Blast zones:** leaving the screen-space bounds around the stage loses a stock. The fighter respawns on a platform above the stage with brief invincibility.
- **Ledges:** grab the stage edge when falling near it. Ledge options: get up, jump, attack. *(Milestone 5+.)*

## Fighters

A fighter is a rig of flat polygons: torso, head, two arms (upper arm → forearm → fist) and two legs (thigh → shin → foot), each part on a pivot. Moves animate by rotating pivots in an `AnimationPlayer`.

Telegraphing comes from motion and color:
- Wind-up poses during startup frames, with the limb tinted toward a warning color.
- A bright flash on the hitting limbs during active frames.
- Dimmed colors during recovery.
- Squash and stretch on jumping and landing, and hitstop on every hit.

The first fighter is a balanced all-rounder. The second, in milestone 6, is a heavier, slower fighter with longer reach, to prove that moves and fighters really are data.

## Style

Neon synthwave vector look:
- Dark background with a perspective grid floor.
- Wireframe mountains and floating wireframe shapes.
- A striped sunset.
- Platforms drawn as glowing outlined slabs.
- Each player has a bright color (P1 pink/magenta, P2 green, P3 purple, P4 yellow), shown on their fighter and an arrow marker above them.

The HUD has a timer at the top and, along the bottom, a card per player with name, damage percent (in a pixel font, turning redder as it rises) and stocks. Arcade touches: "IMPACT!" and "K.O.!" pop-up text, screen shake on strong hits, particles bursting from hits.

Fighters stay flat glowing polygons in the player's color. The stage, HUD and effects carry the style. Free (CC0) fonts and sound come from Kenney.nl or Google Fonts; record the source of every asset in `assets/CREDITS.md`.
