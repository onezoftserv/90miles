# Tasks: el-reparto

## 1. The deal and the data

- [x] 1.1 `Journey.offers`: the stops dealt in order from the first, each from its own dice as before, a stop's deal leaving out every chain an earlier stop's deal offered but its own main line; a stop left short offers what it has; seed 0 the pool in order without them (D1, D2, D4); verify: unit tests of the rule on a fixture journey
- [x] 1.2 `journey.tres`: island 3 holds the reef, the mangrove and the rocky key (1, 1, 0.25); island 4 the reef, the lighthouse, the rocky key and the mangrove (1 each); the guests last (D3, D4); verify: the shipped forks over 2,000 seeds, seed 0 as before
- [x] 1.3 `npcs/ramon.tres`: `Rule_first_rock` (the rocky key, island 3, beside the flotsam line, *Las nasas* by the reef's rows), last in his list (D5); verify: his rules on islands 3 and 4, eight sampled rocky keys fit his traps

## 2. Tests

- [x] 2.1 `test_el_reparto.gd`: the rule, a stop left short, seed 0, the deal reading the seed and the index alone, both shipped stops, the shares over 2,000 seeds, every run's forks, both guests generated at their guest index (D1-D4, D7)
- [x] 2.2 `test_ramon_piedra.gd`: his rocky key rule and lays, sampled rocky keys, one offline player who mends his trap, hauls the four and is paid La Esperanza II on the rocky key (D5)
- [x] 2.3 `test_el_reparto_solo.gd`: one offline player sails to the rocky key as island 3 (Ramón and El Loco there, no rocky key offered at island 4) and to the mangrove as island 4 (mile 35, stage 2, no Ramón) (D11)
- [ ] 2.4 The tests pinned to a shipped-journey seed whose deal moved: new seeds with dated comments (D8); verify: the fork, journey, libreta, lighthouse, rocky key, mangrove, run-bot and travesía suites pass

## 3. Bands, docs and checks

- [ ] 3.1 Bands: the shipped journey before and after, `--heading=first` and `--heading=random`, careful, veteran, novice and four players; record them in the design (D10)
- [ ] 3.2 Docs: `docs/ISLANDS.md` (the journey's forks), `TASKS.md` (the two follow-ups, and this change)
- [ ] 3.3 Final checks: import twice clean, smoke 0 problems, `openspec validate el-reparto`, the affected suites; the full suite in CI's three shards
