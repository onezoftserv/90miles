# Proposal

## Why

`docs/ISLANDS.md` §3 gives the mangrove's hardwood hammock "Only dry campsite; mosquitoes at dusk", and lists "mosquito clouds" among the mangrove's threats. `la-plaga` built the mosquito cloud (`mosquitos`, the `GAS_CLOUD` brain) over the brush of the sandbar, the coast cay and the reef at dusk, and its design left the mangrove for later: "the mangrove family joins when the islands thread's mangrove exists (a data row)". The mangrove now exists, and `TASKS.md` still lists "mosquitoes at the hammock at dusk" among its follow-ups.

Today the hammock is the mangrove's one inland camp, and dusk there costs nothing. With the cloud, the party has a choice at sundown: wait at the hammock beside a fire, wade into a channel, or keep away from the old hammock's trees until night.

## What Changes

- **A second dusk rule on the mosquitoes.** On the mangrove key, in both its looks, one mosquito cloud rises at dusk over the hardwood hammock. It stands on the hammock POI's anchor (`hamaca_dura`), where the old hammock hangs between its trees, and covers the ground round it: about a third of the hammock on the seeds measured (design D1). Night sends it away, as everywhere.
- **The cloud is the one that exists.** It has the same radius of 3 tiles and bites the same way: 0.5 energy and 0.5 Ánimo a second, never health. The water and a fire's smoke keep it off. A fire already burning when dusk comes means it does not rise, because a fire-shy creature spawns at half its count.
- **Its own dice.** The rule rolls from the mosquitoes' own stream, so no other creature on the mangrove moves.
- **Nothing else changes.** The roots get no cloud. The existing rule over the brush of the sandbar, the coast cay and the reef is unchanged, and no other island gets a cloud.
- **Run bot.** The bands decide (design D4).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "Mosquitoes over the mangrove's hammock" (one cloud at dusk on the hardwood hammock, its own dice, the existing bites and counters).

## Impact

- **Data:** `game/resources/creatures/mosquitos.tres` gains a second spawn rule. No script changes.
- **Tests:** a new `test_los_mosquitos_del_manglar.gd` (the rule's data; the spot on generated mangroves of both looks; the first rule untouched) and `test_los_mosquitos_del_manglar_solo.gd` (1 player, offline, through the shell on the mangrove at dusk).
- **Docs:** `docs/ISLANDS.md` §3 (the "Not yet" line and a "Built as" note), `docs/BESTIARY.md` (the mosquito cloud's mangrove), and `TASKS.md` (the mangrove's follow-ups and a `los-mosquitos-del-manglar` entry).
- **Multiplayer:** none new. The host's spawner places the cloud and every client receives it, as for any creature. Each player's meters are bitten on the host.
- **Bands:** measured paired against the feathers' tree (design D5).
