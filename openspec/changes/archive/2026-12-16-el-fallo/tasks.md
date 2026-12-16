## 1. Data

- [x] 1.1 `PoiData.sign_read_effects` (`Array[EffectData]`, the "Sign" group, empty by default) and `resources/pois/el_pilote.tres`: `METER_ADD` Ánimo +5 to the `ACTOR` with limit `ONCE_PER_RUN`, and `SET_FLAG` `pilote_leido`; verify a unit test reads both and finds no other POI with read effects.
- [x] 1.2 The content check (`ContentValidator`): a POI with read effects and no `sign_es`, or an empty slot among them, is reported; verify a unit test with a bad POI and `test_content_validator` on the shipped content.

## 2. The sign knows its POI

- [x] 2.1 `IslandSignData.poi_id`; `IslandLayoutWriter.emit` sets it for a POI's sign; `write` adds it as the `sign` line's fifth word only when set; `parse` reads four or five words and refuses a fifth that names no POI; verify unit tests (the piling's bar: the sign's id is `el_pilote`, the text round-trips with the same hash; a four-word line reads with no id; an unknown id is refused) and `test_island_layout_writer`, `test_las_noventa_millas`, the blue hole's and the buoy's tests still pass.
- [x] 2.2 `SandbarIsland._place_water_and_signs` gives the node `IslandSign.poi_id`; verify the solo test finds the board's node with `el_pilote`.

## 3. The reading tells the host

- [x] 3.1 `IslandSign`: `poi_id`, `read_effects()` (the POI's, or none), `note_opened()` (sends `read` to the host when it has read effects), and `read()` (`@rpc("any_peer", "call_local", "reliable")`, host only: the sender's body alive, not downed, not off the island, within `PlayerBody.HOLD_REACH_PX`; each effect through `EffectApplier.apply`); `SignNote.open` calls `note_opened()` on the sign it opened at; verify unit tests (in reach: +5 and the flag once; a second read: nothing; out of reach, downed or off the island: nothing; a sign with no POI or a POI with no read effects sends nothing).

## 4. Tests

- [x] 4.1 `tests/unit/test_el_fallo.gd`: the data, the check, the text's POI id, the host's checks (unit, bare session).
- [x] 4.2 `tests/unit/test_el_fallo_solo.gd` (1 player, offline, the real shell on the final bar with the piling): the player in the flats beside the board presses E, reads the ruling and gains 5 Ánimo, the flag is set; a second read gains nothing; and the blue hole's or the buoy's sign changes nothing (or a sign with no POI).
- [x] 4.3 `tests/unit/test_el_fallo_net.gd` (host and client): the client's read lands 5 Ánimo on the host's copy and the client's meter shows it, the flag is mirrored; a client out of reach lands nothing; the host's own read works.

## 5. Docs, balance and checks

- [x] 5.1 `docs/ISLANDS.md` row 17 and "The piling" ("Built by `el-fallo`"), `docs/CONTENT_MANIFEST.md` (`el_pilote` done), `TASKS.md` (the change; content-batch-12's leftovers); verify by reading them.
- [x] 5.2 Bands on the shipped journey (careful 1–20, four players 1–10) in frozen worktrees against this change's base (el-fardo), written into design D7; verify the numbers sit in the targets or say why not.
- [x] 5.3 Import twice, smoke, the full GUT suite in its three shards, the four Python tool suites and `openspec validate el-fallo`; verify all pass.
