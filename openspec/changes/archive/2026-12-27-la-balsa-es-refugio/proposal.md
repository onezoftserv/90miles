## Why

"Get on the raft", says the game to whoever a raid crab killed. "At night: fire, water or the raft", says the feral dogs' page in the album. She sheltered only a circle of 1.25 tiles round the cell she sails from. She is drawn six tiles by three, and her work answers from anywhere on that picture, so whoever waited at her far end was bitten and robbed on her deck. And the crabs of the beach climbed her wherever one stood: nobody can tell them from the raid's, and all of a night's together can take 90 health.

Two more things came with the water's edge that land crabs now keep to (`al-agua-no-se-meten`): on the night of a king tide most of them came out standing in the sea, and one piece of food across a channel held a beach's crabs in front of it all night.

## What Changes

- A beached raft shelters whoever stands anywhere on her, from raid crabs, land crabs and feral dogs. None of them comes aboard, and what lies on her is out of their reach.
- They go round her, and one that stood there as she was finished walks off, whoever is aboard.
- Land crabs come out only where they may stand at that moment: not in the sea of a king tide, not under the raft.
- A land crab that finds no way to a piece of food lets it be for a while and goes for the next.
- The land crab's page in the album says so.

## Capabilities

### Modified Capabilities

- `creatures-ai`: where raid crabs, land crabs and feral dogs may stand, whom they reach, where land crabs come out and what food they go for.

## Impact

`creature_world.gd` (`on_raft`, `deck_of`, `rafts`, `food_ashore`), `creature_brain.gd` (the way round, until now the raid crab's own), `night_raid.gd`, `pack_hunt.gd`, `night_thief.gd`, `creature_spawner.gd`, `raft_bed.gd` (`deck`), `creature_data.gd` (`keeps_off_rafts`), `land_crab.tres`. No number of a raid, a pinch or a bite changes. The host decides, as before, and nothing new is sent.
