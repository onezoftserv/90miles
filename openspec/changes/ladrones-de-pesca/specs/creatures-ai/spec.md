# Spec Delta

## MODIFIED Requirements

### Requirement: Behavior state machines
Behaviors SHALL be implemented as reusable state machines in `game/scripts/ai/`: `patrol_circle_strike` (sharks), `hidden_ambush` (eels, crocodile), `pack_swarm` (barracuda), `drift_trap` (man o' war), `night_thief` (crabs), `swoop_steal` (gulls), `catch_thief` (pelican, frigatebird), `gas_cloud` (mosquitoes), `grab_drag` (crocodile), `static_hazard` (ants, manchineel), `ambient` (sperm whale, songbird, booby), `perch_ride` (the final gull).

#### Scenario: Shared ambush behavior
- GIVEN an eel and a crocodile
- WHEN they are spawned
- THEN both use the same `hidden_ambush` state machine from `game/scripts/ai/`

#### Scenario: Shared ambient behavior
- GIVEN a songbird and a booby, each with `ambient` and no other script
- WHEN a solo player's mid crossing spawns both
- THEN both use the same `ambient` state machine and each gives its +5 morale once a day to that player

#### Scenario: Shared catch thief behavior
- GIVEN a pelican and a rabihorcado, each with `catch_thief` and no other script
- WHEN they are loaded
- THEN both use the same `catch_thief` state machine, and only their data differs

### Requirement: Frigatebird
The `rabihorcado` SHALL use `catch_thief` on the shore line's catch: by day it comes to a player waiting at a line within 12 tiles of its station, and when a fish bites after it has watched that wait for 3 s it takes the fish at 20%, then flees for 60 s before it comes home (the theft ends its visit). It stays airborne and is never catchable. It replaces the pelican where it spawns (reef and rock cays, 40%, rolled once per island from its own dice) so two catch thieves never stack.

#### Scenario: Solo fisher on a reef cay
- GIVEN a 1-player run fishing on a reef cay where a rabihorcado spawned in place of the pelican
- WHEN the player reels in 10 catches with the dice at 20%
- THEN 2 are taken, each theft ends the bird's visit, and no pelican steals

## ADDED Requirements

### Requirement: Pelican
The `pelican` SHALL use `catch_thief`: one on a beach cell of every island past the sandbar and the coast cays (its station). By day a player waiting at a line from dry ground within 10 tiles of the station draws it to hover over them; while it hovers within 1.5 tiles of that spot it counts the current wait, shown as its drawn windup filling, and the count starts again when the player lets go. When a fish bites on the line after it has watched 5 s, it takes the fish at 30% (the bait is spent either way) and goes on watching the same player. At night it stays at its station and takes nothing. It takes only a fish off the line: never the spear's or the net's catch, nor food on the ground or in hand. More players bring no more pelicans.

#### Scenario: A lone fisher waits too long
- GIVEN one offline player with no lure and no Pesca practice fishing with a line from dry ground by day under the pelican
- WHEN 10 fish bite with the dice set so the bird's roll succeeds on 3
- THEN the player lands 7 fish and the pelican, still over them, has taken 3

#### Scenario: Reeling fast
- GIVEN one offline player with a lure (a 4 s wait) fishing under the pelican
- WHEN a fish bites
- THEN the pelican has watched less than 5 s and the player lands the fish

#### Scenario: Fishing at night
- GIVEN one offline player fishing with a line at night near the pelican's station
- WHEN a fish bites
- THEN the pelican stays at its station and the player lands the fish

### Requirement: Catch thief spawning
A spawn rule with `own_dice` SHALL roll its chance, its count and its spots from a stream seeded with the run seed, the island and the creature id, and SHALL roll its chance once per island stay. When a creature spawns on an island, the creatures it lists in `replaces_creature_ids` SHALL be removed from that island and SHALL NOT spawn on it again during that stay.

#### Scenario: The pelican and the frigatebird never share a cay
- GIVEN a solo run on a reef cay whose rabihorcado roll succeeds
- WHEN the island's creatures spawn
- THEN there is one rabihorcado and no pelican, and no later phase brings the pelican back

#### Scenario: Adding the birds moves no other roll
- GIVEN the same run seed and island with and without the pelican and rabihorcado files
- WHEN the island's creatures spawn
- THEN every other creature spawns in the same place

#### Scenario: The first islands have no catch thief
- GIVEN the sandbar furnished with its creatures
- WHEN it starts
- THEN there is no pelican and no frigatebird on it
