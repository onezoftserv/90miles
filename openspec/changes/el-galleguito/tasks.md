## 1. Data model and sync

- [x] 1.1 `creature_data.gd`: the "Perch ride" group (`perch_rider_line`, `perch_seen_line`, `perch_theft_line`, `perch_dropping_line` as `DialogueLineData`, `perch_dropping_after_s`)
- [x] 1.2 `creature.gd`: `theft_serial` and `theft_peer`, appended to the sync list for `PERCH_RIDE` creatures only
- [x] 1.3 `perch_ride.gd`: a take grows `theft_serial` and sets `theft_peer` to the robbed rider's peer
- [x] 1.4 `content_validator.gd`: `check_perch_lines` (lines on a creature that does not perch, a line without Spanish or English, a dropping line without its time or a time without its line)

## 2. The shipped gull

- [x] 2.1 `assets/art/creatures/galleguito_frames.tres` from the gull's two sheets (idle and perch standing; circle, hop and hover in flight; move kept)
- [x] 2.2 `creature_art.tres`: the `galleguito` entry (circle, hop and hover airborne at 15 px, perch its perched state, the gull's shadow)
- [x] 2.3 `resources/creatures/galleguito.tres`: the numbers of D1, the feather counter, codex, hint, sight line, codex order 36, PERCH squawk, the four lines and 40 s
- [x] 2.4 `resources/apuntes.tres`: the galleguito's note

## 3. The lines on screen

- [x] 3.1 `scenes/ui/perch_watch.gd`: the four moments of D4 on every peer over every player, the witness, silent first look, waiting for a screen or a bubble, dropped with its gull
- [x] 3.2 `run_hud.gd`: make and bind the watch, pass it the screen flag

## 4. Tests

- [x] 4.1 `test_el_galleguito.gd`: the shipped data (rule, numbers, counters, lines, frames, art entry, note, sight line), the validator's three reports, the theft count and peer on the host, the watch's moments with a crossing rig (silent first look, rider once, seen within sight, theft by peer, dropping clock, clean variant, waits for a bubble and a screen)
- [x] 4.2 `test_el_galleguito_solo.gd` (1 player, offline): through the game shell, the last crossing out of the final bar carries the shipped gull, which lands on the lone player (+10 Ánimo, the flag, the rider line said); on a crossing, the theft and dropping lines, and the feather holder never robbed
- [x] 4.3 `test_el_galleguito_net.gd` (host and client, ENet): on both peers the client's player says the rider line and the host's the seen line; a theft on the client's head reaches the client (count, peer, the line on both peers)
- [ ] 4.4 Run the touched and neighbouring tests (perch ride, sightings, crossing creatures, apuntes, album, creature art and sounds, art tracked, endings), then import twice, smoke and the full GUT suite in its 3 shards; the four Python tool suites

## 5. Docs and balance

- [ ] 5.1 `docs/BESTIARY.md` "The final passenger": "Built as (`el-galleguito`)" with the lines, who says them and the calls of D6–D7
- [ ] 5.2 `docs/ISLANDS.md` §6, `docs/CONTENT_MANIFEST.md` (birds, the lore beat), `docs/LORE.md` §8 row, `TASKS.md` (the follow-up struck, the entry)
- [ ] 5.3 Bands on the shipped journey, main against this change, careful 1–20 and four players 1–10, paired; the table in design D10
