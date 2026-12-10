# Tasks: first-voices

## 1. Content

- [x] 1.1 `game/resources/npcs/ramon.tres`: identity, one spawn rule (`reef_traps`, POI `lobster_traps`, island 3 to 3), one favour (`ramon_la_nasa`: has 2 driftwood, take 2, give 1 lobster and 2 rope)
- [x] 1.2 `game/resources/dialogue/ramon_talk.tres`: `greet` (5), `ramon_la_nasa_offer` (2), `ramon_la_nasa_met_after` (1), `chat` (7), `ramon_la_nasa_active` (3), `ramon_la_nasa_done` (3), `ramon_la_nasa_after` (2), the two prompt lines; Spanish with English, soft variants for the two lines that swear
- [x] 1.3 `game/resources/dialogue/ramon_libreta.tres`: `met` (3)
- [x] 1.4 `game/scenes/npc/looks/ramon.tres`: `body_man`, skin row 1, `outfit_tee_shorts`, `hair_1`, clothing ramp white / light steel blue / heather / smokey ash (master palette)

## 2. Standing on the reef

- [x] 2.1 `NpcPlacement`: the rule that matches an island, the POI's anchor from the generated island's records, the nearest free dry reachable cell
- [x] 2.2 `NpcKeeper` (child `Npcs` of `IslandTravel`): the host places on every island load and tells every peer and every joiner; each peer stands `NpcBody` in the session
- [x] 2.3 `NpcBody` (`scenes/npc/npc.tscn`) and `NpcLookData`: the figure, the talk point, the prompt's words

## 3. Talking

- [x] 3.1 `NpcTalk`: first meeting, rotation per player, the favour's states, the prompt's words
- [x] 3.2 `NpcTalkPanel`: the capture panel's card for a local talk; reveal, hold, press, close rules; `hud_holds_interact`
- [x] 3.3 The favour on the host: conditions checked, steps and rewards applied, overflow dropped at his feet, `ramon_la_nasa_done` run flag, `set_quest` to every peer
- [x] 3.4 The libreta line: `Libreta.write_note`, `LibretaKeeper.note`, written when the first talk's panel closes

## 4. Tests

- [x] 4.1 `test_first_voices.gd` (12): data, both languages, panel and libreta caps, the rule, the cell on 8 seeds, talk order, the figure
- [x] 4.2 `test_first_voices_solo.gd` (11, the shell with 1 player offline): island 3 only, restart, prompt and hold, intro and rotation, walking away, refusal, the favour once, overflow, nothing hunts him, the libreta once, a new run remembers nothing
- [x] 4.3 `test_first_voices_net.gd` (2, host and client): the client sees him, only the talker hears, the favour shared; a joiner is told
- [ ] 4.4 The full GUT suite and the smoke run on the merged branch (run by the thread that merges the four parallel slices)
- [ ] 4.5 A host and a client by hand, two processes

## 5. Docs

- [x] 5.1 `docs/GAME_DESIGN.md` §11
- [x] 5.2 `docs/CHARACTERS.md`: "In the build today" under Ramón says what is built and what is not (2026-12-10; the entry itself is unchanged, pending the owner's call 3 in design.md)
- [ ] 5.3 Before archive: read `reference/` (not cloned where this was built) and replace the "not verified" notes in design.md with file and function names
