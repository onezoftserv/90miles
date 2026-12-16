# Tasks

## 1. The hammock's dusk cloud

- [x] 1.1 Append the second spawn rule to `game/resources/creatures/mosquitos.tres`: context ISLAND, family MANGROVE, phase DUSK, terrain HAMMOCK, `poi_ids` `hamaca_dura`, count 1, chance 1, not hostile, `own_dice`; leave the first rule as it is. Verify the import twice and the smoke run are clean.
- [x] 1.2 Write `game/tests/unit/test_los_mosquitos_del_manglar.gd`: the new rule's data, the first rule unchanged, a count of 1 for a party of one to four, and `CreatureSpawner.poi_spots` on generated mangrove keys of both looks (seeds 1–10) giving the hammock's anchor on HAMMOCK ground. Verify it passes.
- [x] 1.3 Write `game/tests/unit/test_los_mosquitos_del_manglar_solo.gd` (1 player, offline, through the shell on the mangrove key): one cloud at the hammock's anchor at dusk; ten seconds in it cost about 5 energy and 5 Ánimo and no health; a fire lit before dusk means no cloud; night removes it; the sandbar's brush cloud is unchanged. Verify it passes.
- [x] 1.4 Run the tests this touches (`la-plaga`'s, the mangrove's, the river mouth's, `el-viejo`'s, the content check, the creature data tests) and verify they pass with no test re-pinned; import twice and smoke clean.

## 2. Bands and the run bot

- [x] 2.1 Measure the paired bands of design D5 (before: the feathers' tree; after: this change; same seeds): the shipped journey (careful 20, four players 10) and `--heading=mangrove_maze` (careful 20, four players 10). Verify that only runs through the mangrove differ, and record the numbers in design D5.
- [x] 2.2 Decide the run bot by D4: add a rule only if a band leaves its target, and verify it by re-running that lane; otherwise record that nothing was tuned. Import twice, smoke and the touched tests stay clean.

## 3. Docs

- [x] 3.1 `docs/ISLANDS.md` §3: take the mosquitoes out of the mangrove's "Not yet" list and add a "Built as (`los-mosquitos-del-manglar`)" note. Verify that it matches the data and the tests.
- [x] 3.2 `docs/BESTIARY.md`, the mosquito cloud: a built note for the brush (`la-plaga`) and the hammock (this change). Verify that it matches `mosquitos.tres`.
- [x] 3.3 `TASKS.md`: strike "mosquitoes at the hammock at dusk" in the mangrove's follow-ups and add a `los-mosquitos-del-manglar` entry with the tests and the bands. Verify that `openspec validate los-mosquitos-del-manglar` passes.

## 4. Integration

- [x] 4.1 Run the whole GUT suite in a frozen copy (import twice, smoke, the three shards) and verify that every test passes.

## Workflow follow-up

- Open the PR after `las-plumas` (#304) merges, rebased on its squash.
- Archive the change in the next docs PR after it merges.
