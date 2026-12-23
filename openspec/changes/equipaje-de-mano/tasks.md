## 1. Six slots

- [ ] 1.1 `resources/medidas/equipaje.tres` with every text of `lines.md`, number 8, grade 2, no clashes, rule `worn_pocket`, value `crafting_tuning.tres:slot_count` 6; `on_saturdays` as task 5.1 finds.
- [ ] 1.2 A test reads every recipe, stage of the raft, order of a neighbour and route: none asks for more kinds at once than six slots with the tool in one.
- [ ] 1.3 The rows that teach the bundle and the locker, asked by `BagRoom.NO_SLOT_KEY` of the player's own prompt, each once for each player and kept with the run; only with the rule on.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. What is worn

- [ ] 2.1 `Inventory`: the slot and the pocket of each worn thing, the cap of eight and of fourteen, taking off, swapping one for another of the same place, handing it over, dying.
- [ ] 2.2 `Equipo.blow_off` from the first slot again after each thing it takes, and `RunSaveKeeper._fill_bag` with the worn ones one at a time (design D8); `_fill_bag` has a test with the belt and no medida, and `blow_off` has one with a made-up garment that a squall takes and that adds slots, for nothing in today's game is both.
- [ ] 2.3 The nine lines and the one for four things on, each once a run, to the wearer only; the card's words; the refusal and the squall's warning.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_equipaje.gd`: the count for each set of garments; the cap; a bundle and a cooler in the pocket that goes; a full bag and each garment on and off; the hat in every slot of the bag in turn, the last included, with the bag full and half empty; seven garments worn and fourteen slots full that come back as they were.
- [ ] 3.2 `test_equipaje_solo.gd` (exactly 1 player, offline, through the shell): the first beach with each oficio and with a keepsake that brings a thing; a hat lost with everything full, on the sand and at sea; a kept run with ten slots; the still, the raft and the locker built with six; back to the title and a run with twelve.
- [ ] 3.3 `test_equipaje_net.gd`: a guest born with twelve; one who joins halfway; a worn hat on both screens.
- [ ] 3.4 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd` and the readers of texts with the new ones.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. The bot

- [ ] 4.1 It dresses, ties a bundle with a full bag and leaves the least useful thing; each habit can be turned off.

## 5. Measure, documents and checks

- [ ] 5.1 The bot with `--medidas=equipaje`: careful, middling and novice, 40 numbers alone and 20 with four, against none, and each pair with the medidas already built, 20 numbers alone; to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 5.2 Captures: the strip with six, eight and fourteen, on the phone's size too; the card of a garment; the row of the bundle.
- [ ] 5.3 `docs/GAME_DESIGN.md` §6 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/equipaje-de-mano.md` with a box for the slot of Experiencia that the documents name and the game does not have.
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
