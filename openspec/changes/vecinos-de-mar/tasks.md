## 1. The deal and the room

- [ ] 1.1 `VecinoTuning` (one file a neighbour: asks, gives, Ánimo, answers, and the phrase of each thing for its prompt, `lines.md`) and `resources/vecinos/` with the eight and the pass's numbers (`share` 0.5, `window_s` 15, `come_s` 5.5, `alongside_s` 4, `offer_before_s` 3, `gap_tiles` 2, `at_share` 0.35, `quiet_before_waterspout_s` 30.5, `quiet_after_mat_s` 9, `hold_s` 1, `manatee_width_tiles` 2, `islands` 1 and 2; the 13 and 18 s round a squall come from `CrossingTuning`'s own windows).
- [ ] 1.2 `VecinoDeck.dealt(run_seed)`: whether, then the highest of one roll an id; side, look, the manatee's lane, the order of the things on the empty raft and which rider speaks, by the same dice (SHA-256, as `IslandSeeds.rng_for`); nobody at 0; held off under GUT as set pieces are, with a pin.
- [ ] 1.3 `CrossingBeat.Kind.VECINO`, last, with `time_s`, `extra` and `lane` as design D5 says; `from_array` learns it. `VecinoPass.applied`, last in `Crossing.launch`, keeping the plan's `boss_beat`.
- [ ] 1.4 Count again how often a stretch is found, with `desde-el-cayo` in (`v2-specs/facts/a4-sea-room.gd` in the project files does it), and write the table in design D4.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The meeting

- [ ] 2.1 `CrossingVecino` (state, answer, goodbye, effects, marks), in `play_state`, `apply_play`, `rebind` and `setup`, on the timeline of design D3. `CrossingResult.vecino`, written in `Crossing._finish`, in `to_dict`, optional in `from_dict`, and in `RunSnapshot.RESULT`.
- [ ] 2.2 `VecinoPoint`, one or two on the rail, the prompts and what is missing (`hud_text.tres`), with `bag_item` empty and a `wait_key` of its own. `InteractPrompt.waiting_lines` asks the point first and its parent second, and fills the no-room line as `bag_lines` does.
- [ ] 2.3 The manatee's lane: `beat_width_tiles` gives its width and `beat_hits_vessel` is asked once, at its beat's time; that function also says "no" when no vessel is left, so ask for the vessel first.
- [ ] 2.4 `lines.md` as data, both languages; the bubbles; first or again by each peer's profile.
- [ ] 2.5 The swimmer's tip from the plan's reef line.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. What is remembered

- [ ] 3.1 The libreta's line on the next island: `LibretaKeeper._on_island_loaded`, after `arrive()`, goes through `travel.landed_results`, and for one with a neighbour whose `riders` has this peer's living player writes the line under the key `vecino:<id>`.
- [ ] 3.2 The ending's line: `resources/npcs/vecinos.tres`, made as `el_ahogado.tres` is: no spawn rules, slot `credits`, endings [0, 1, 2, 4], one FLAG_SET condition on `vecino:<id>:<answer>` for each line, those flags in `ending_flags`, `remembers_across_runs` false.
- [ ] 3.3 `LoQueTrae` (the key `vecino:<id>`, certain, near), `RecuerdosKeeper.met`, and the first two trips in `QuienSigue` (`quiet_trips` 2 in its tuning).
- [ ] 3.4 Import, smoke and GUT pass.

## 4. The looks

- [ ] 4.1 The drawings as `docs/v2/art/vecinos-de-mar.md` has them: its sheet, its rows, places, frames and seconds are taken as they are. Copy `docs/v2/art/sheets/vecinos.png` to `tools/art/fixes/mood/`, with its row of `mood_fx.json`, its name in the two `License.txt` and in `tools/art/test_mood.py`'s list. The node `Vecino` of `crossing.tscn`, which names the sheet, is written in `docs/v2/art/data/crossing_vecino.txt`. In `game/assets/CREDITS.md`, add `art/sea/vecinos.png` to the row of the player's character parts: five of the men have the game's own body, MetroCity (JIK-A-4, CC0).
- [ ] 4.2 What the code has to give them (the page's last list): `crossing_vecino_look.gd` draws the row and frame, turned round in the east but for the man with the 4, who has a row of his own there; a speaker node over the anchor for each of the six who speak, at the page's offsets; the picture at its place 3 s before the rules call it alongside, on the clock the page gives, so that it is there when it speaks; the wake for those who have one, only while the picture keeps up with the raft; the item's own icon on the empty raft; one second more of drawing after the 15 of design D3. `InteractPrompt.vessel_key` learns `VecinoPoint`, and what is missing (`_show_waiting`) goes under the rider as the prompt does, not over the rider's head, where it would cover the bubble. The bubble, as "With the large letters" of the page has it: `SpeechBubble` gets `wide_px` (0 as it comes; 280 here, a rider's words for the manatee and the empty raft included: with the large letters a line of more than two rows at 160 px is laid at up to that) and `keep_off` (empty as it comes; here the riders' columns, or the empty raft's picture when a rider speaks for it), which `_clear_windows` tries to honour before it gives it up and before it turns the plate under; `CoopSession.show_bubble` hands both on. `RunHud` holds `meter_voices` for the 15 s, as it does while a danger is called.
- [ ] 4.3 A capture of each, alone and with four, by day and by night and with the large letters, looked at one by one: at the opening line (2.5 s), at the answer and at the goodbye; one in the west with nine rows of meters.

## 5. Tests

- [ ] 5.1 `test_vecinos_de_mar.gd`: the deal over 20,000 numbers (half; each of the files there are within 1 point of an even share; the same twice); the stretch for one to four riders from both islands; no other beat of the plan moves; a plan with no room; a plan with a squall's warning or a cutter in port inside the stretch.
- [ ] 5.2 `test_vecinos_de_mar_solo.gd`: exactly 1 player, offline, through the shell: each of the eight answered, one let by, no thing to give, no room in the bag, the paddle first, sent back to island 1, the manatee with a lane on either side, quitting at sea and going on (one coconut fewer, no mark, the neighbour due again), quitting on the next island before and after its libreta line, the libreta and the ending, sent home without a line. And the words: every line of `lines.md` with the large letters, in both languages and on both sides, in at most two rows, over the figure from the opening line on, clear of the course strip, its row and the meters.
- [ ] 5.3 `test_vecinos_de_mar_net.gd`: a client answers, two at once, a joiner, a rider who comes back; a joiner on island 2 gets no libreta line on island 3.
- [ ] 5.4 `test_letra_entera.gd`, `test_el_ingles*.gd`, `test_el_espanol_parejo.gd`, `test_de_tu_a_tu.gd` and `test_reirse_de_to.gd` read the new texts; a test holds the limits at the top of `lines.md`.
- [ ] 5.5 Import, smoke and GUT pass.

## 6. Measure, documents and checks

- [ ] 6.1 The run bot, careful and novice, alone and with four, 40 numbers with a neighbour dealt and the same 40 with the deck held off. Landings, health and what the first crossing gave, in the pull request and to the Duet chat, with D10's numbers.
- [ ] 6.2 `docs/GAME_DESIGN.md` §8, `docs/CHARACTERS.md` "Minor NPCs", `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md` (built), `tasks/vecinos-de-mar.md`.
- [ ] 6.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
