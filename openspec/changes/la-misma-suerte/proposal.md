> v2, built on the branch `v2` from 2026-12-30. First of the daily's ten changes (`docs/v2/daily-seeds-challenges.md`; the order is in `docs/v2/README.md`). Needs `la-misma-mar` (#541), which deals the seas. Written on 2026-12-22 against main `1ff7d80b`; check the file names again before starting.

## Why

Since `la-misma-mar`, two people with one run number meet the same islands, the same weather and the same seas. They still do not get the same fish: the net, the spear, the snare, the bad can, the pelican and the boa's grip all ask the machine's own dice, which nobody seeds. And three animals that come out with the hour share a die with everything that walks, so two evenings of one number differ because a crab turned left.

The daily is a trip everybody plays once. If your third cast brings a fish and mine does not, with the same number, on the same beach, that is a raffle.

It also makes a bug report worth more: the number in it brings back the bad can too.

## What Changes

- **Each loose roll belongs to the run's number**, the island, the player's seat, what they were doing and how many times they had done it there. Your third cast on this island answers the same for whoever has your number and your seat.
- **Quitting does not roll again.** The counts are kept with the run and come back as they were on arrival, so the cast you did not like is the cast you get.
- **Whatever comes out with an hour** (sand flies, mosquitoes, the night's crabs) rolls for that day and that hour, not with the die the animals walk by.
- **The lightning, the plane, the drone, a scattered landing and the bird that picks a rider** put the players in the order of their seats before picking one. Today they use the network's own numbers, new on every connection.
- **The first island waits for the trip.** With friends, its animals stop walking about while the lobby fills up.
- **A test** refuses a new roll that nobody seeded.
- **Solo:** all of it, offline; one player is seat 0.

**What is not promised:** the same luck. Two people walk differently, meet things in another order and arrive at another hour.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: ADDED "Loose rolls belong to the run", "The loose rolls of what a player does", "The loose rolls of what a thing does", "The counts are kept with the run", "No roll without a seed".
- `creatures-ai`: ADDED "What comes out with an hour".
- `coop-networking`: ADDED "Players in seat order before a die", "The first island waits for the trip".
- `crossing`: MODIFIED "Arrival scatter" (in the order of the seats and not of the peers).

## Impact

- New: `game/scripts/run/run_dice.gd` (static; no autoload).
- Changed: `scripts/run/run_record.gd` and `run_snapshot.gd` (the counts), `scripts/crafting/hand_work.gd`, `effect_applier.gd`, `trap_keeper.gd`, `lectura.gd`, `scenes/structures/nasa.gd`, `chest.gd`, `scripts/ai/catch_thief.gd`, `hidden_ambush.gd`, `creature_spawner.gd`, `scripts/npc/leccion_role.gd`, `scripts/crossing/crossing_encounter.gd`, `scenes/net/coop_session.gd`, `scripts/world/lightning_keeper.gd`, `avioneta_keeper.gd`, `drone_keeper.gd`, `scripts/levels/arrival_scatter.gd`, `island_travel.gd`, `scripts/ai/perch_ride.gd`, `scripts/net/suertes.gd`, `scripts/run/party_save_keeper.gd`, `scripts/crafting/item_user.gd`, `scripts/world/concurso_keeper.gd`, `scenes/structures/set_piece_site.gd`, `tests/helpers/run_bot.gd`, `pad_bot.gd`. Four that only draw get a seed of their own: `scenes/art/wind_stance.gd`, `scenes/crossing/crossing_sharks.gd`, `scripts/art/body_water.gd`, `scripts/art/hunter_swim.gd`.
- No number a player can see changes. Three things change in play. On the first evening of the sandbar the sand flies come six times in ten, as their file says; until now they nearly always came. And the night's crabs come out of other holes in each run: until now whoever landed by night met them in the same ones in every run, because the island's die starts at 90 and nothing had spent it (design D3). A party that starts from the lobby meets the patrol boats `guardacostas-stealth` asks for its size on the sandbar, 2 with two or three players and 3 with four; until now it met 1, because the island was laid out before anybody was in it (design D9).
- About 1,150 lines: 260 of code, 760 of tests (the draft of 2026-12-23), 130 of documents.
