# Proposal: el-rebote

## Why

The owner asked for Don't Starve Together's animation patterns. A player's figure is a still frame when it stands, and it changes nothing when it is hit, picks something up, sets off or stops: the hurt blink is the only reaction. In DST every action has a small squash or stretch (a flinch on a hit, a bend to pick up, a lean into a step), and an idle body breathes. The game reads as stiff without them.

## What Changes

- `BodyBounce`, a damped spring on one squash share, scales the player's drawn sprite about its feet line. Kicks: a hit squashes (0.22), a take dips as the item reaches the hands (0.14, from `TakeFly`), setting off stretches (-0.1), stopping settles (0.08), a drink or meal nods (0.1), a swing lunges (-0.15), and each tick of work (`WorkFx`) beats the worker's body (0.12), DST's chop and dig loop. A kick settles in about a quarter of a second.
- A body standing still for 1 s breathes: one pixel taller and back, each half held 0.9 s, stepped so the pixel art never blurs (SPD's two-frame idle).
- A creature gets the same spring: a blow squashes it (from the synced `hit_serial`), its windup crouches it up to 0.15 (anticipation, from the synced `windup`), and a windup released from halfway or more stretches it (-0.25, the lunge). A perched creature is drawn at its own size.
- Only a body on its feet bounces: never one that swims, dives, lies, falls or is dragged.
- Every number is data: `game/resources/bounce_tuning.tres`.

## Solo

Drawing only on every peer, from states each peer already has (health, thirst, hunger, drawn motion, the take flight). `test_el_rebote.gd` has exactly one player, offline.

## Calls made without the owner

1. Squash the sprite, not redraw frames: no new art is needed, and it applies to every look slot at once.
2. A one-pixel stepped breath instead of a smooth one: a smooth scale of a 28 px figure at native resolution makes rows flicker.
3. A creature's anticipation reads the windup the host already syncs for creature-tells, so the crouch and the claws agree on every peer.

## Impact

Drawing only; nothing in the simulation changes and nothing is synced.
