## Why

The final passenger is promised in four places: `docs/BESTIARY.md` "The final passenger", `docs/ISLANDS.md` §6, the five endings' `galleguito_a_bordo` lines and the endings' picture layer. The perch ride that carries it was built in `creature-perch-ride` (2026-11-14) with a test gull only. That change left the shipped data and art for later, and the final chain family it rides out of did not exist until `las-noventa-millas`. So no gull ever rides the last crossing. Its four lines and its codex entry were never written, and no ending has ever said its galleguito line. TASKS keeps "the galleguito on the last crossing" open among the final approach's follow-ups.

## What Changes

- **The shipped gull.** A new creature file, `galleguito`, with the numbers the BESTIARY and the perch ride's spec give:
  - It rides out of the final island on every run: a crossing rule on the final family at chance 1, once a run, not hostile.
  - It circles 4 s, then lands on the rider carrying the most food.
  - Every rider gets +10 Ánimo once a run as it lands, and the run flag `galleguito_a_bordo` is set.
  - Every 60 s it has a 50% chance to take one food item its rider carries in the strip, and it never flies off after a theft.
  - A shoo makes it hop to another head; with nobody else aboard it circles 5 s and lands again.
  - The *Pluma de galleguito* spares its holder, as it already does from the island gulls.
  - It gets a codex entry (the line the BESTIARY wrote for it under the seagull), a first-sight line, a note in the libreta, and a squawk as it lands.
- **Its own frames, no new picture.** `galleguito_frames.tres` is cut from the island gull's two sheets. It stands on a head with the standing frames, so it no longer flaps when its rider walks. It circles, hops and hovers with the spread-wing flight frames. Its art entry lifts it in flight and draws no shadow on a head.
- **Its four lines.** CreatureData gains a "Perch ride" group: a rider line, a seen line, a theft line and a dropping line (with its clean variant), plus the seconds before the dropping. Each line is a `DialogueLineData` (Spanish, English and a clean variant). A new HUD watch, `PerchWatch`, runs on every peer over every player, the way the spoken meter lines do, so everyone sees the exchange with no message sent:
  - the player it first lands on says the rider line ("Se me sentó en la cabeza como si tuviera visa.");
  - one teammate who sees it land, the first in peer order, answers with the seen line 2 s later;
  - the player it robs says the theft line;
  - its rider says the dropping line once it has sat on their head 40 s.
- **A theft every peer can see.** On each theft, `Creature.theft_serial` grows and `theft_peer` names the robbed player. Both are synced only for perch riders, the way a patrol boat's serials are, so every peer knows who was robbed and puts the theft line over them.
- **The content check** reports perch lines on a creature that never perches, a line without both languages, and a dropping line with no time.
- **Solo:** the lone player is the rider. They get the Ánimo, the flag, the rider, theft and dropping lines, and the feather's protection. Nothing needs a teammate.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "The final gull's lines", ADDED "A perch rider's theft reaches every peer".
- `content-data`: ADDED "Perch lines on a creature".
- `art-pass`: ADDED "The galleguito's frames".

## Impact

- **Code:**
  - `creature_data.gd`: the "Perch ride" group.
  - `creature.gd`: `theft_serial` and `theft_peer`, added to the sync for perch riders.
  - `perch_ride.gd`: grows it on a theft.
  - New `scenes/ui/perch_watch.gd`; `run_hud.gd` makes and binds it and passes it the screen flag.
  - `content_validator.gd`: `check_perch_lines`.
- **Data:**
  - `resources/creatures/galleguito.tres`;
  - `assets/art/creatures/galleguito_frames.tres`;
  - a `galleguito` entry in `creature_art.tres`;
  - a row in `resources/apuntes.tres`.
- **Docs:** `BESTIARY.md`, `ISLANDS.md`, `CONTENT_MANIFEST.md`, `LORE.md`, `TASKS.md`.
- **Tests:**
  - `test_el_galleguito.gd` (data, validator, the watch's moments);
  - `test_el_galleguito_solo.gd` (1 player, offline: the shell's last crossing out of the final bar, and the theft, dropping and feather on a crossing);
  - `test_el_galleguito_net.gd` (host and client: who says which line, the theft on the client's head).
- **Balance:** every run's last crossing now carries the gull, so the shipped bands are measured again (design D10).
