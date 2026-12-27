## 1. The raids

- [ ] 1.1 `resources/medidas/cangrejo.tres` with every text of `lines.md`, number 2, grade 1, no clashes, `on_saturdays`, rule `cuota`, and its values over `threat_tuning.tres`: `first_raid_index` 1, `wave_token` 4, `wave_base` 5, `landing_grace_s` 45, the two warning lines.
- [ ] 1.2 A tool walks 400 islands of each family, the two drawn ones and every variant: each has its nest at 8 or more steps, and where there was one it has not moved.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. La cuota

- [ ] 2.1 `cuota_tuning.tres` (two a head, one a night, one late, the small food by threes) and its class; `Nest`: `PAID`, `owed`, `fed`, the pieces, what was in them; owed asked again on a landing, a death, a leaving and the warning; a kick refused from the first piece on and a payment on a kicked one, each with its words; who kicked it in, told to the rest.
- [ ] 2.2 `RaidDirector`: no wave from a paid nest, a wave in line sent back in, `RaidWarning` drops its line then; with the rule on, the wave stands in a line from the nest (design D12) and not on shuffled cells.
- [ ] 2.3 The counter in `crab_nest.tres`, `Feeding` passing over it without the rule, the handle on in every state, the prompt with its count, `shown_fed` (-1 on a nest kicked in, until the night is over) and `shown_owed` synced on the nest alone (design D9). A dead friend's piece (D10).
- [ ] 2.4 The rows (dusk, a landing by night, a piece, the last one by what was in it, late), over the warning at `HudNotice` ALERT; the nest's words, once a run, near it by day; the libreta's line after the first quiet night.
- [ ] 2.5 A run put down and gone on with has its nest: the nights, the pieces, paid or kicked in, the raid already come (`RunSaveKeeper._shared_cost`, `RunSave._shared_worst`, the party's).
- [ ] 2.6 What one sees (`docs/v2/art/la-venganza-del-cangrejo.md`): the clerk, the shut nest, the plates at both sides, the first in line with the complaint, the nest 8 px higher with the rule on and its words at 24 px, one scrap of the notebook for the whole line; the sheets, their rows and the credits.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_la_cuota.gd`: what is owed by players and nights; each kind of food; bad food; a plant with no name; small food by threes; the bait; paid through deaths and landings; a wave in line, and where each one stands beside water, a thicket and a fire; the states and their refusals.
- [ ] 3.2 `test_la_venganza_solo.gd` (exactly 1 player, offline, through the shell): the first night on both first islands and each of their variants with nothing left, with one piece, with two; the raft half built; in the shallows, on the raft, by the fire, walking; a night landing at 45 s and its row; put down with one piece in and with the nest kicked in; three nights on one island; the last island standing still; a run without the medida, whose prompts are today's.
- [ ] 3.3 `test_la_cuota_net.gd`: two pay it between them; a guest's prompt with the wave in line; one who joins at one piece; a death that makes four enough; a dead friend's piece; who kicked it in.
- [ ] 3.4 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd` and the readers of texts with the new ones. `test_raid_director.gd` stays as it is: it speaks of runs with no medida.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Measure, documents and checks

- [ ] 4.1 The bot with `--medidas=cangrejo`: careful, middling and novice, 40 numbers alone and 20 with four, against none, and each pair with the medidas already built, 20 numbers alone; to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 4.2 Captures: the nest with one plate of two served and somebody paying in front, twelve crabs in line with a player beside them, the prompt with its count in both languages, the row at dusk.
- [ ] 4.3 `docs/BESTIARY.md` "La cangrejera", `docs/GAME_DESIGN.md` §9 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/la-venganza-del-cangrejo.md`.
- [ ] 4.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
