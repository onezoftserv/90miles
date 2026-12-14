# Design: la-marea-roja

## Decisions

- **A run flag, not a sky state.** The weather manager rolls only sky states; the `MODIFIER` kind has no reader. The red tide changes no sky, wind or light, only what the sea's food does, so it is a run flag the items' own effects read (`FLAG_SET`), and run flags already reach clients and joiners (`los-finales`). The bestiary's "two days" become the reef's stay: the norte (`el-norte`) keeps reef stays short, and every reef of the run carries it, so a red-tide run is felt from island 3 to the last reef.
- **One in five runs, from the run seed.** The same run is the same tide for every peer and on a restart. Seed 0 never has it, so the islands as drawn (and the tests that use them) are unchanged.
- **Cooked too.** The toxin of a real red tide survives cooking, and the bestiary's counter is "eat coconuts, crabs, eggs", not "cook it". 60% from the bestiary, 20 health over 30 s like the raw food's own poison. On raw fish it rolls beside the raw poison.
- **The Pescador is not spared.** His exemption (`el-pescador-crudo`) is for raw seafood; the tide poisons the fish, not the cooking.
- **Telling.** One spoken line when it starts (the bestiary's "the water smells"). No tint: the water's colour is the islands' art, and the line names the cause and the cure.

## Reference games

- DCSS: level feelings and branch-wide conditions said once on arrival (`_dgn_check_fishy_level` and the arrival messages). Borrowed: one line on arrival that names a level-wide rule.
- Brogue CE: level-wide hazards that change what is safe (`deep water`, `rot` on food is not a thing there). Little to borrow.
- Shattered Pixel Dungeon: special levels with a rule for the whole floor (`SecretLevel`, challenges like `NO_FOOD`). Borrowed: a run-level condition that removes one source of food.
- Don't Starve Together (wiki page "Seasons", "Spoilage"): seasons that change what food is available. Borrowed only as the idea that the world sometimes takes a food source away; nothing else.
