Two pull requests (design D22): sections 1 to 4 build the place and list it with weight 0, so no run draws it; sections 5 to 9 bring its people, the hook and the weight. Do not ship a version with only the first.

# The place

## 1. What a face can say

- [ ] 1.1 `PAVED` at the end of `DataEnums.Terrain`, and in every list that names dry or walkable ground: `IslandLayout.WALKABLE`, `NpcPlacement.DRY`, `ContentValidator.SET_PIECE_GROUND`; not in `IslandLayout.LAND` (where a piece of the secret cay may hide) nor in what is dug, planted, dressed or scattered over. `grep -rnE 'T(errain)?\.(ROCK|STEEL_DECK)' game/scripts` is the list to walk through, one by one, with `test_the_deck_is_dry_walkable_ground` of `test_la_boya.gd` as the model: among them `IslandValidator.LAND`, `PoiPlacer.LAND_TERRAIN` and a glyph of its own in `IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS`. A fire is not in that list: its number goes in `placement_terrain` of `resources/recipes/small_fire.tres`, which `test_fire_anywhere_solo.gd` pins. `RumboKeeper.cell_near_site` passes over paved cells and, on an island that has any, over the raft's bed (`RaftBed.under`): otherwise the fork's arrow post stands where the guard stops. Where the layout names the post's cell (`flecha` in `poi_cells`) it reads that and looks no further. Its tiles, and its stones on the water cells beside it, as `docs/v2/art/hotel-piso.md` says, and its step sound.
- [ ] 1.2 `ChainVariantData.absent_creature_ids` and `absent_set_piece_ids`, asked through one static question, `ChainVariants.leaves_out(layout, id)`: in `CreatureSpawner._matches`, which both the spawn and `call_patrol` go through, before a rule draws; in `SetPieceSites.standing`; in `sandbar_island.gd` before `Humareda.furnish`, `Chalupa.furnish` and `Chapuzon.furnish`, which are asked only the chain's family today; and before `DominoNight.lay_box`. The validator refuses an id that does not exist.
- [ ] 1.3 `IslandGlyphData.look` (StringName): in `CoopSession._spawn_pickup`'s message with the row, on `WorldItem` (picture from `decor_art.tres`, name from the look's own entry); in the pick-up's record in `IslandLayout._read_cell`, and passed on by every spawn of a row in `sandbar_island.gd` (`_grow_party`, `_refill`, `_help_who_stayed`), so a party's extra wood is umbrellas too; kept when a pile is taken in part and gone when a thing is dropped. A saved run keeps it with the row it came from and needs no new field.
- [ ] 1.4 Tests: `test_piso_de_hotel.gd` (walks, does not swim, does not dig, lights a fire, tide), the two absences on a stand-in variant (200 numbers of the coast cay the same with and without; each of the four pieces pinned on, and an informer's call, bring nobody), the look (host, joiner, dropped).
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The island

- [ ] 2.1 `resources/islands/variants/coast_cay_veintiseis_palmas.tres` from `map.md`: rows, glyphs, walls, shade (`shade_glyphs = "_HrmSsUTqfn"`), buildings (`metadata/shelter_glyphs = "Hrm"`: only the four bungalows go through `_place_shelter`; the main building, the ranchón and the shed are one decor scene each, of one or more pictures that sort by their own foot, hung on the one cell of `M`, `q` and `s`), looks, group `hotel` on its six rows, `replaced_landmark_ids`, the four places by name (`tendedera`, `altavoz`, `flecha`, `amarre`; the last two are no entry of `pois`, so they have no picture and no words), name and description, `absent_*`. Listed in `coast_cay.tres` with weight 0.
- [ ] 2.2 The seven signs (the arch's `A` and the stop's `Z` with an empty `look`, because their scenes carry the words: `carries_words` in the decor's entry, and `IslandSign.write_on_thing` draws no board; the boats' `v` too, whose cell hangs the `DecorLook` `hotel_botes`, 8 px east, as `docs/v2/art/hotel-playa.md` has it), the three landing lines in `voz_propia.tres` (state `llegada_coast_cay_veintiseis_palmas`), and the lines for coming within 3 tiles of the hooked raft and for the first pole, mattress, cord, jug and drink, each on its own flag of the profile, as every line of one's own.
- [ ] 2.3 The tap: `drink_effects` with no pay-back, and a new field `IslandLayoutData.drink_prompt` (empty: `drink_shore`) that `DrinkSpot` reads for its prompt and its sound: today both are a constant, and the good water would be offered as brackish. `drink_tap` in `resources/hud_text.tres` and `resources/hand_sounds.tres`; a dressed copy of the layout keeps the field.
- [ ] 2.4 What the dressing may use here: a pool of `colonia`, `diente_de_perro` and `monte`, `parajes.zones` (3, 3), never on the paving, and `keep_tiles` 5 as on the coast cay. `ParajeDresser` keeps a drawn layout's `poi_cells` too (`keep_cells`, as `generated` does with its places; no drawn island names any today): the loudspeaker and the stage are no glyph, and without it one run in twenty has a stone among the dancers.
- [ ] 2.5 `tests/hooks/pre_run.gd` pins the coast cay to the standard for every test that asks for no variant.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. The hotel's pictures

- [ ] 3.1 The buildings, the pool, the paving and the looks of `art-pass`, "The hotel's pictures", with the painters of `tools/art`, in the sizes of `docs/ART_RULES.md`. The art thread has drawn them: begin at `docs/v2/art/hotel.md`; `docs/v2/art/hotel-piso.md`, `hotel-casas.md` and `hotel-playa.md` say which sheet goes where, at which point and in which order, and the people of section 7 are in `hotel-gente.md`. `HotelGround` (`scenes/levels/hotel_ground.gd`), furnished by `sandbar_island.gd` for this variant, lays the pool with its light, the lobby's floor, the stage, its string with the bulbs off and the microphone; the loudspeaker is the upright `DecorLook` of the place `altavoz`. Two new folders with their `License.txt` (own work): `game/assets/art/characters/hotel/` for whoever is painted whole, and `game/assets/art/finds/` for what is taken, carried or served and is bigger than an icon; `finds` goes into `ACTOR_DIRS` and `OUTLINE_DIRS` of `tools/art/check.py`, into `ACTOR_FOLDERS` of `tests/helpers/art_checks.gd` and into `OUTLINE_DIRS` of `test_art_tracked.gd`, whose `LOOSE` takes the parts the pages' rows call loose. A look's `picture_rect` is taken from its drawn pixels.
- [ ] 3.2 The main building's front opens round whoever stands behind it, as the sala's does.
- [ ] 3.3 Captures by day, at dusk and at night, at 640×360, of the landing, the row of lounge chairs (whole, and with two poles taken), the pedal boats, the lobby, the bungalows, the booth and the stop; looked at one by one, and in the pull request.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests and documents of the first

- [ ] 4.1 `test_veintiseis_palmas.gd`: the layout loads with nothing out of reach; the count of every thing against the standard's; the seven signs; the walks of the table in `design.md`, each within half a second; `RaftBed.under(terrain, raft_site)` is columns 14 to 19 of rows 45 to 47, and nothing on it is a roof, a sign or a palm; the arrow post stands on `flecha`; 200 numbers dressed; with weight 0, the coast cay's faces on 4,000 numbers are what they were.
- [ ] 4.2 `test_veintiseis_palmas_solo.gd`, exactly 1 player, offline, through the shell with the variant pinned: the landing, the tap, a raft built from nothing, the grapefruit back and the poles not, no patrol in a whole day.
- [ ] 4.3 `test_el_caserio.gd` and `test_item_sources.gd` say what changed (a third face, listed with weight 0; `driftwood` found under another look). The readers of texts with the new ones (`test_letra_entera`, `test_el_ingles*`, `test_el_espanol_parejo`, `test_de_tu_a_tu`, `test_reirse_de_to`).
- [ ] 4.4 `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `tasks/veintiseis-palmas.md`.
- [ ] 4.5 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# Its people

## 5. The guard

- [ ] 5.1 `HotelTuning` and `resources/hotel_tuning.tres` with every number of design D24 and of this change's specs: none stays as a constant in a script.
- [ ] 5.2 `HotelRound` (pure): from the island's clock, the second his round set off and the tuning, the cell, where he faces and what he is doing: the round, the booth, the boats, the show's stop, midnight at the corner and midnight anywhere else. The host sets that second as the party lands. Tested by itself against the table in `design.md`.
- [ ] 5.3 `HotelKeeper` in `scripts/world/hotel_keeper.gd`: `furnish` on every peer from `sandbar_island.gd`, for this variant only; `step` on the host; one call with the whole state and one with a line and its number; to a joiner the state only; bounds on every message. Copy the shape of `Chapuzon` and the seconds of `InspectorKeeper`, not their code paths.
- [ ] 5.4 The sight: `NpcSight` with 5.9 or 4 tiles (6 beside the show, as wide as his light there; a test stands somebody on the middle of (13,27), (13,30), (13,33) and (13,36), at 6.0 tiles from the road, and he calls nobody; `DayClock`: dusk and night against dawn and day), less the fallen, the held and whoever he has just walked out. The call, the seconds that run on out of his sight, the second and the third call within a minute, several at once with their own ends, a rest got up, and the press that tells him the truth.
- [ ] 5.5 The walk to the stop. The black is `ScreenFade.fade_out` on that player's own peer (4 s, no press skips it, `fade_in` after), with its one or two rows on an overlay of the hotel's own one layer above it, as `RestOverlay` is for a sleeper: `set_line` takes no line under a `fade_out`, and a `cover` holds one for 1.5 s and ends at any press. Any press under way ends (`interaction_hold.cancel`: a fallen friend they were dragging stays too) and what is in both arms is left where it was; then on every peer, at once and under the black, `IslandArrival.land` at the stop as `SinGasolina._set_down` does it, the body unseen and `pinned` there until the 4 s are up or until they drop from the game. Never `IslandArrival.hold` (design D11). The companions after, and his way back.
- [ ] 5.6 `HotelShortage` (pure): what is missing, from the rows of group `hotel` and the pick-ups that still lie on them; what is taken from the bag, the tied sack and what lies loose within 3 tiles, but for what lies on its own cell; laid back on the cells, empty ones first. Nothing else takes from a player.
- [ ] 5.7 The mark over the called player through `BodyMarks`, its bar filling as the patrol's does, with the eye closed while he does not see them; the notice of the first call, once a profile.
- [ ] 5.8 Import, smoke and GUT pass.

## 6. The hook

- [ ] 6.1 One question on the island, "does somebody hold the raft?", with the holder of `y-la-balsa` and the hook as its two answers: `IslandRoutes` (every way of the raft refused, nothing spent), `RaftTow`, `InteractPrompt.raft_lines`, `Objective`, and `RestKeeper` (lying down to wait: here while the man of the boats sits by the hook, and up when he goes). Two may never answer at once on one island, and a test says so.
- [ ] 6.2 The hold at the launch point, 6 s, the flag `hotel:balsa` in `kept_flags`, the launch point disabled for one step on every peer when it completes, so nobody sails on the same press. A raft built there, or landed after the flag, is free.
- [ ] 6.3 Number 7 and its hook drawn while hooked; the notice; a raft left hooked is a raft left behind (`se-vende-balsa`).
- [ ] 6.4 Import, smoke and GUT pass.

## 7. The others and the show

- [ ] 7.1 `NpcSpawnRuleData.variant_ids`, read in `NpcPlacement.rule_for`, which takes the variant as an argument from its four callers (`npc_keeper.gd` twice, `carrier_talk_keeper.gd`, `favour_lays.gd`) and from `LoQueTrae`; `NpcKeeper._pois` reads `poi_cells` on a drawn island; the validator.
- [ ] 7.2 Zenaida: `resources/npcs/zenaida.tres`, her talk by the hour, by the raft's state and by whether anybody carries rope, the swan (1 cloth, once a run, to the first), her one call from the clothesline as the raft comes free, her figure and portrait.
- [ ] 7.3 Cuco: his hours, his walk along the shore, the hook refused within 4 tiles, the 10 s of a line, and other words once there is no raft on the hook; no memory of anybody.
- [ ] 7.4 `HotelView`: the lantern, the trio, the singer and the guests, and over `HotelGround`'s string the lit bulbs with the stage's lights, all from the clock; nobody in it is solid or can be pressed. The son from the loudspeaker as a place that is heard; the keys; the written sound.
- [ ] 7.5 The libreta's line on the next landing, by who rode; the last page's review by two run flags, `hotel:paseo` when anybody is walked out and `hotel:paseos` the second time, both in `kept_flags` (flags are all that a kept run and the clients get). How many times each player was walked out is the keeper's own count: in its state to every peer, moved with `PeerBook.move` on `player_rebound`, begun again with the island.
- [ ] 7.6 Import, smoke and GUT pass.

## 8. Which runs

- [ ] 8.1 Weight 0.6, the village 0.8; the chooser puts the hotel's numbers last in the book's first four trips; the version of the series goes up by one (`la-serie`), and its test's table is dealt again. `LoQueTrae` leaves out what the drawn face leaves out (`ChainVariants.leaves_out`) and the people of another face, and a number whose island 2 is the hotel joins the twelve of its test: otherwise the chooser counts a fire and a dinghy that never come. `test_el_caserio.gd` again: the village weighs 0.8, a drawn face is the village or the hotel, and the shares are those of "The weights hold over many runs".
- [ ] 8.2 Count over 4,000 numbers and over 200 made-up players of 20 trips, and write what came out in design D2 if it moved.
- [ ] 8.3 Import, smoke and GUT pass.

## 9. Tests, measure and documents of the second

- [ ] 9.1 `test_la_ronda.gd`: where he is at any second, held up or not; from the landing, on the screen at 3 s and at the raft from 8 to 17, by day and during the show too; the places he never sees; the longest gap at the raft; the show; midnight at the corner, on the causeway and in the middle of a call.
- [ ] 9.2 `test_el_custodio_solo.gd`, exactly 1 player, offline, through the shell: called behind a bush, in the pool, at the hook; called twice, and a third time; the truth told; back in his sight with 2 s left; walked out with hotel things, with one's own, with both arms full, asleep, with a companion, on the last second of the hook; no flag of a capture, no Ánimo lost, the run goes on; back to the raft before him.
- [ ] 9.3 `test_numero_siete_solo.gd`: free at night, at seven in the morning, at lunch and during the show; refused by day; lying down at three in the afternoon until he goes; mended while hooked; a raft of one's own making; left behind and for sale on the next island; towed by nobody.
- [ ] 9.4 `test_veintiseis_palmas_net.gd`: a client is called and gets away; one walked, three not; a friend who dies, and three who sleep, during the black; two called together and two called 2 s apart; two at the hook; one keeps Cuco busy with 150 ms and a hand's delay between the two presses; a joiner during the black; a client who drops while called.
- [ ] 9.5 `test_veintiseis_palmas_guardada.gd`: put down with the raft free, with it hooked, during the walk to the stop, alone and as a party; the hotel's things laid again and in no bag.
- [ ] 9.6 `test_hud_text`, `test_la_habladera`, `test_seguir_sin_perder` and the readers of texts with the new states, voices and flags; and one check more, that no Spanish line of the hotel says whether the player is a man or a woman.
- [ ] 9.7 The run bot unhooks, waits for the lunch or the night, and keeps 8 tiles from the paving when he is within 10; `--hotel=no`, `--variant=coast_cay:veintiseis_palmas`. `tests/manual/coop_full_run.gd` compares the hotel's state between the machines.
- [ ] 9.8 40 numbers each for the careful one alone, the novice alone and four careful ones, the hotel pinned against the standard pinned: landed, seconds on the island, causes, captures. The table goes in the pull request and to the Duet chat, with the numbers of design D24.
- [ ] 9.9 Captures: the lantern, the mark, the show, the black screen with two rows, in both languages and both sizes of letters, looked at one by one.
- [ ] 9.10 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md` (built), `tasks/veintiseis-palmas-gente.md`.
- [ ] 9.11 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
