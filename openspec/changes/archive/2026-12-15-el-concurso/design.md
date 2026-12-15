# Design: el-concurso

## Context

The proposal quotes the docs: set piece 11, "The radio contest | Rock cave | El loco's radio picks up a Miami station giving away a prize to "the first balsero who calls"; the VHF is the only way". `TASKS.md` adds the fisherman's follow-up: "the radio contest (set piece 11) can set the same flags once built". The radio cave row of the rocky key is "El loco de la radio; radio fragments; a car battery | Sells "news"…". El Loco's own lines are in `dialogue/el_loco_talk.tres`. In one of them, Florida is heard clearly at night, and so are its music and its mattress ads.

What exists:
- **The cave** (`la-piedra`): `pois/cueva_de_la_radio.tres` stands on every rocky key, in the colony and the quarry (`la-cantera` keeps it). Its 3×3 shade and roof lie round its anchor (`IslandLayout.poi_cells`), and its anchor cell is bare rock that can be walked. El Loco stands beside it (`NpcPlacement`: never on the anchor, at least a cell away), and his talk is a thing's interactable (priority 0). The rocky key is dealt at island 4, two of three times, when the party turns the post toward it.
- **The VHF** (`el-canal-68`): `items/vhf.tres`, found in the fishing village's middle house (the coast cay's `caserio`, about one coast cay in three). Its one use (CALL, 3 s, durability 1) sets `pescador_radio` on a far or final island. Elsewhere it is refused with "Pura estática…". Its text: the battery gives one call, and "hay que estar cerca de los Cayos pa' que alguien te oiga".
- **Set pieces**: `SetPieceSites.rolled` (the piece's own dice) and `SetPieceSites.fits` (its place filters, `el-dron`). `el-apagon` reads a piece's clock trigger with `ConditionCheck.clock_holds`. Choices are data (`ChoiceData`: `needs`, `effects`), and `SetPieceSite._take` applies them on the host. A choice's run flag (`SetPieceSites.flag_of`) closes a once-a-run piece.
- **Effects**: `EffectApplier` interprets TAKE_ITEM, SET_FLAG and METER_ADD. A METER_ADD whose target is NEARBY_PLAYERS lands on every living player within its radius of the actor (`la-botija`).
- **The fisherman**: any of `EstrechoTuning.fisherman_flags` brings him. A run flag set in play shows its `HudText.flag_lines` line on every peer, never on a join. The note row shows one text at a time, and the latest replaces it.
- **A keeper of a moment on the island**: `DroneKeeper` (`el-dron`) is a session child at the same path on every peer. The host decides, sends the start, the end and the joiner's state, and a view draws on a sky layer and asks the audio service for a loop's level and side.

## Goals / Non-Goals

**Goals:**
- The contest as the doc has it: on the rocky key, at El Loco's radio, won only with the VHF.
- A reason to carry the VHF from the village to the rocky key.
- A prize worth hearing: the party's names on Miami radio.
- Solo first, and every peer the same.

**Non-Goals:**
- The car battery, Yunior's phone charger and radio fragments. Those are the cave row's other items and are the companions thread's or later work.
- El Loco's "news" for sale, which needs a currency.
- A contest anywhere but the rocky key.
- A run-bot rule (D11).
- Changing the VHF's own use: on a mid island it still hears only static. The call goes through El Loco's antenna, and only while the show is on the air.

## Reference games

- **Brogue CE**, `src/brogue/Movement.c`, `useKeyAt()`: a key used on its own machine's cell opens it, and when the key is "disposable here" it is used up there. **Borrowed:** an item that does its special thing at one place and is used up there. The VHF reaches Miami only through El Loco's antenna, during the show, and the call spends it. **Rejected:** a key bound to its own spot. The VHF is any VHF, and away from the cave it keeps its own use.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Wandmaker.java`, `interact()`: the quest giver pays his reward when the hero carries the item he asked for (`belongings.getItem`), wherever it is packed. **Borrowed:** a prize paid at a resident's place for an item the player carries, read from the whole inventory, not only the hand. **Rejected:** a quest asked for by talking. Nobody asks for the VHF; the radio announces the prize.
- **DCSS**, `dat/dlua/lm_timed.lua`, `timed_marker()` with `dat/dlua/lm_tmsg.lua`, `timed_msg()`: a timed portal that is heard from afar (`perceptible`: within hearing) with its messages graded by distance, and that closes on its own when its time runs out. **Borrowed:** a window that opens with a line, is heard by distance at its place, and closes on its own. **Rejected:** a random length and interval messages. The show has a fixed length, and its music is the only clock.
- **DST** (wiki "Pig King/DST"): at the king's place a short contest pays out to the players who take part. It starts only when the area is clear and night is not close. **Borrowed:** a short contest at a resident's place that pays the party. **Rejected:** rival fighters and shares of the prize. Here the first caller wins one prize for the whole party, and the show is at night, when Florida is heard.

## Decisions

**D1. A set piece of its own, on the rocky key.** `set_pieces/radio_contest.tres` (the manifest's id). It holds:
- the island context and `chain_ids` [`rock_colony`]. The colony and the quarry are both that chain, so both are named.
- `required_poi_ids` [`cueva_de_la_radio`]. The first present anchors the piece, as the data field says.
- `chance` 0.5 and `once_per_run` true.
- `duration_s` 150.

The island furnishes the contest's keeper only when three things hold: the piece fits its chain (`SetPieceSites.fits`), the island holds the cave in its standing POIs, and the roll holds (`SetPieceSites.rolled`, its own dice). A run in which its choice's flag is set (it was won) never furnishes it again. Why one stay in two: the contest already needs a rare path. The village must come up at island 2 (about one run in three), the party must take the VHF and choose the rocky key at island 4, and they must still be there at night. Half of those parties get the show, so it stays a surprise and not a plan you can count on.

**D2. When it airs.** The piece's trigger is a clock condition (TIME_IN_PHASE night, 30 to 150 s into it). Night starts at 420 s, 20:00, and an hour is 30 s, so that is 21:00 to 01:00. The host reads it the way `el-apagon` does (`ConditionCheck.clock_holds` on the session's climate). The show starts at the first moment the trigger holds while a player is on the island (`DroneKeeper.on_the_island`), once a stay, and stays on the air for the piece's `duration_s`, 150 s or five hours, ending by 06:00 at the latest. Why at night: El Loco's own line ("De noche se oye clarita"). Why a slot that closes at 01:00: a show that started at 05:30 would end in the day. A party that lands after 01:00 waits for the next night's window if it is still there. Why a fixed slot and not dice: radio shows air at a set hour, and a party that heard about it can plan the next night (it airs once a stay). The moment waits while nobody is on the island, for the reason `el-dron` D3 found: the island's furniture stays until the next island loads.

**D3. The opening line.** Every peer whose own player is on the island reads it when the show starts: «¡El radio de El Loco, sin pilas y to', cogió una emisora de Miami! «¡Premio pa'l primer balsero que llame!» El que tenga un radio de mano, que corra pa' la cueva.» Why everyone on the island and not only those within earshot: the rocky key is small (1,300 to 1,700 cells), El Loco turns it up, and a player with the VHF at the far end has 150 s to get there. Players at sea read nothing, as with the drone. The station is unnamed ("una emisora de Miami", `docs/LORE.md`), and so is its host.

**D4. The call.** The radio is an interactable (`ConcursoRadio`, `Radio` under the keeper) at the centre of the cave's anchor cell, the cave mouth.
- **Prompt:** `call_station`, "Llamar" "a la emisora".
- **Hold:** 3 s, the VHF's own CALL time.
- **Priority:** 1, so while it is offered it comes before El Loco's talk beside it, and a pick-up in the cave comes after it.
- **Offered** (`usable_by`) while the show is on the air and not won, to a player who can act (alive, on their feet, nobody's captive, on the island) and who carries the VHF anywhere in the inventory.
- **On the host:** when the hold completes, the keeper reads the same rule again, so a client's own prediction of the hold changes nothing.

Why carried and not in hand: the call is the hold at the radio, not the item's use, and the hold is deliberate. A player at the cave who presses the VHF's own use still hears static. Its use is the far islands' call, and it is not changed.

**D5. The prize, as data.** The piece's one choice, `llamar`:
- `needs` [HAS_ITEM `vhf`, the actor].
- `effects`: TAKE_ITEM `vhf` ×1 from the actor (its one call); SET_FLAG `pescador_concurso`; METER_ADD Ánimo +15 to NEARBY_PLAYERS within 6 tiles.

The host applies them in order through `EffectApplier` with the caller as actor, as `SetPieceSite._take` does, sets the choice's run flag (`set_piece:radio_contest:llamar`) and ends the show. Why +15: hearing your names on the radio from Miami is worth more than `la-balsa-en-la-sala`'s quiet window (+5), and as much as the funeral's rite in the set piece table. Why within 6 tiles: the players in and round the cave hear it live. Why the flag: the station asks the boats on channel 68 to look out for the party, so it is the Strait's fourth fisherman flag, read like the others (`EstrechoTuning.met_by`). It is a new flag and not `pescador_radio`, so its line says what happened.

**D6. Lines when the show ends.** A win shows one line, the flag's (`HudText.flag_lines`, on every peer as every flag line is): «¡Ganó el balsero del cayo! ¡Se lleva un colchón ortopédico!» Y al aire le pidieron a los del canal 68 que los esperen en el Estrecho. The mattress is El Loco's mattress ad. The choice carries no outcome line, because the note row shows one text and the latest would replace the flag's line. A show that runs out with no call is read by every peer whose own player is on the island: «¡Ya tenemos ganador: una señora de Hialeah!» Ni balsera era. La señal se fue como vino. Both end the music and the glow.

**D7. Every peer.** `ConcursoKeeper` (`Concurso` in the session) stands on every peer from the same roll, and its radio at the same path.
- **Host to clients:** `receive_on_air(left_s)` when the show starts. Each client reads the opening line if its player is on the island, then counts down for its music and glow. The host sends `receive_over(won)` when it ends, and each client reads the closing line when not won and its player is on the island.
- **Joiners:** on `join_state_sent`, a joiner or a player back in the run gets `receive_on_air_state(left_s)` while the show is on the air, with no line.
- **A client's call:** its body's hold on the host. The flag goes as a run flag, and the Ánimo through the host's meters.
- **Solo:** nothing is sent.

**D8. Drawing.** While on the air, the radio's dial glows as a warm 2×1 light in the cave mouth, and every 0.7 s a note (a pixel eighth note in the palette's cream) rises 14 px from it over 1.6 s, fading as it goes. Both are drawn on a sky layer (the drone's light's) so they show at night, when the show is on. Drawing only, with no texture: a few rects.

**D9. Sound.** A new loop, `radio_concurso`: two bars of our own figure at a dancing tempo, with a syncopated piano-like square figure, a plucked bass, a clave-like click and a güiro scrape. Every voice is squeezed into a small speaker's band over a breath of static. No song is quoted, no station named, and nobody speaks. The view asks the audio service for it each frame: full within 4 tiles of this peer's player, nothing past 20, from the radio's side. It asks 0 when the show is over or the view leaves. It goes on the ambience bus in the songs tier, like the Músico's songs: heard near its place, over the beds, under the alarms. It is a place's music, not a warning. Why not `radio_faena`: the work radio drives that loop by its own rule (day only, near camp work), and one loop with two owners would fight over its level. Its recipe, bank entry, mix tier and licence are done as for every generated sound.

**D10. Solo.** The same rules with one player. A lone player with the VHF hears the show, walks to the cave and calls, and the +15 lands on them alone. Nothing needs a teammate.

**D11. No run-bot rule; measured.** The bot never calls: the call is a fisherman flag, and `el-canal-68` D11 measured the flag with `--flags`. The bot reports what it heard (`RUNBOT concurso`: stays it stood on, shows aired, won). The measure runs the rocky key's heading (`--heading=rock_colony`), with the same seeds pinned on (`--set-piece=radio_contest:1`) and off (`:0`). Measured 2026-12-15 on the change's tree: **50 pairs, every pair the same run** (same end, game seconds, stays and path). Careful solo 12/20 on both sides, veteran 8/10 on both, four players 4/10 on both (seed 10 stalls on the same capture loop on both sides), novice 0/10 on both. With it pinned on, the contest stood on the 38 runs that reached the rocky key and aired on 9 of those stays: most bot stays leave before 21:00. No call was won, since no rule calls. What a call gives (the fisherman on the Strait) is the flag `el-canal-68` measured. Nothing is tuned. The veteran's 8/10 on this heading is over the 65% band on both sides, as the main path's careful and veteran rows already were (noted for the next rebalance); the contest does not move it.

**D12. Checks.** The contest's tuning is a tuning file, not content, so the content check does not read it. Its set piece is content and passes the set-piece check as it is: one choice and no cells, since a generated island names no set-piece cell. The tests hold the rest:
- the piece fits the rocky key alone, at night, with 0.5;
- its choice takes the VHF and sets a flag of the Strait's fisherman;
- the tuning names the piece and the choice, and its numbers are positive.

Test files:
- `test_el_concurso.gd`: data, fit, dice, clock, the call's rules, the prize and the lines.
- `test_el_concurso_solo.gd`: one player through the shell on the rocky key.
- `test_el_concurso_net.gd`: a host, a client's call and a joiner during the show.

## Risks / Trade-offs

- **A fisherman for a call already owned:** a party that brings the VHF to the rocky key would have met him anyway by calling from a far island. The contest moves the call earlier, adds the Ánimo and keeps it safe from losing the VHF on the way. It adds no second fisherman, since he takes the last patrol's place once.
- **The bot's presses at the cave:** while the show is on, the radio's priority could take a press the bot meant for the rope in the cave. This happens only if the bot carries the VHF, and the bands show any effect.
- **Archive order:** the MODIFIED requirements here are written over `el-dron`'s. Archive `el-dron` first.
