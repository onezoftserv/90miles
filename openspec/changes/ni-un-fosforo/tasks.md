## 1. Fire comes from fire

- [ ] 1.1 `resources/medidas/fosforo.tres` with every text of `lines.md`, number 16, grade 2, clash `temporada`, rule `fosforo`; `on_saturdays` as task 4.1 finds. `candela_ajena.tres` (2 tiles, half a second, 3 s of grace) and its class.
- [ ] 1.2 `Llama.near`: a lit fire, a lit stove, a raft's lamp, a flare, scrub that has flared, a light that burns in a hand or on the ground, an ember of 3 s. One question for all, with whose own hand does not count.
- [ ] 1.3 The fire's site (laid and fed with no flame, lit when one comes), the small fire, the stove and the raft's lamp job ask it, each when the spec says; the refusals, the job of the decoy fire (`job_decoy`) held back while nothing burns, with the lighter's and the flint's own line once a run.
- [ ] 1.4 A light in the hand: catches in half a second, burns by day, goes out 3 s after it leaves the hand and at once in water one can't stand in (`TerrainQuery.stands_in`, never the body's `SWIM`); work with both hands and sleep leave it burning, and a fall gives it the same 3 s on the ground; beside a fire it spends nothing; it goes on aboard and through the landing. `WorldItem.lit`: a lamp or a torch on the ground keeps what the hand had. Driftwood as a light, piece after piece, and the relay (design D13, D16). The rows, the hint under a lit fire and the libreta's line.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The neighbor

- [ ] 2.1 The held values; `humareda.gd` lights one a stay whatever the run's mark and whatever a heading sells (if `mas-letra-chiquita` is not in yet, its part of this goes as a box in that change); the cell one can walk to first; the cups; how it is told, by the island's number; its last minute; the second lighting after rain; nobody puts it out, and one's own prompt; the boat that came for the smoke goes.
- [ ] 2.2 The words of section 4 of `lines.md` with the rule on, and none with it off.
- [ ] 2.3 What is seen: copy the drawings of `docs/v2/art/ni-un-fosforo.md` as its tables say, and build what it asks of the code: the hand up and the hand down, what stands or lies beside a body, the names over a flame, the unlit icons, the fire laid, the raft's lamp. A run without the medida draws what it draws today.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_la_llama.gd`: each kind of flame near and out of reach; one's own hand; the grace; swimming, shallows, rain, both hands on a load, an oar and a sleep that leave it burning, a fall that gives it 3 s, the last piece; day and night; a stack of six; an unlit chismosa set down at dusk that stays dark, a lit torch set down by day that burns; a torch across a crossing and through a landing.
- [ ] 3.2 `test_ni_un_fosforo_solo.gd` (exactly 1 player, offline, through the shell): the errand on the crescent from the neighbor's fire to one's own, asleep by it as the squad lands; the wood laid first; a lighter, a flint and a full chismosa that do nothing; three islands running with a fire each, one of them sold by a heading; the first night with it still lit; one rained out and lit again, and rained out twice; the boat that leaves; the lighthouse with none; the fishing boat by night; a kept run with the lamp lit; a run without the medida.
- [ ] 3.3 `test_ni_un_fosforo_net.gd`: a guest lights theirs from the host's; two sticks in relay; a hold on the neighbor's fire that does nothing; a joiner sees what burns, in hands, on the ground and on the raft.
- [ ] 3.4 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd` and the readers of texts with the new ones.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Measure, documents and checks

- [ ] 4.1 The bot with `--medidas=fosforo`: careful, middling and novice, 40 numbers alone and 20 with four, against none, and each pair with the medidas already built, 20 numbers alone; how many islands had a fire of one's own, and how often the guard came to the neighbor's first; to the Duet chat. If the careful one lands less than half of the numbers it lands without it, it is not for Saturdays (`el-sabado-con-medida` D3).
- [ ] 4.2 Captures: the errand by day and by night, the guard at the neighbor's fire with one's own thirty steps away, a torch aboard.
- [ ] 4.3 `docs/GAME_DESIGN.md` §6 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/ni-un-fosforo.md`.
- [ ] 4.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
