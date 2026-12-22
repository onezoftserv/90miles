## MODIFIED Requirements

### Requirement: Rats in the freighter's hull
Every shipwreck reef (chain `wreck_freighter`) SHALL stand three or four ship rats (`rata`) by the freighter's hull. They are a creature posts rule appended after every other: each within 4 tiles (Chebyshev) of the hull's cell, on scrub, beach, dune or rock, at least 6 tiles walked from the landing, and more than 1 tile from anything else that stands on the island and from each other. Each nests where it stands. A rat runs the land crab's night-thief machine with three rules of its own data, by day and by night alike (it names no active phases and never leaves):
- Every 30 s it takes one food item lying on the ground within 6 tiles of its nest (`prowl_tiles`) and runs off with it. It never takes a sealed tin (`spared_item_ids`: `canned_food`), and never food a player carries.
- It wanders only within 6 tiles of its nest. A thief whose `prowl_tiles` is 0 (the land crab) roams as before.
- It never enters within 5 tiles of a lit fire, and inside that light it runs out of it.
- It nips a player who stays next to it for 3 damage, once a second, at most `thief_bites` (3) times in its life, then keeps away from players.
- A player holding the galley's caldero within 1.5 tiles of a rat may trap it (a 1 s hold, prompt "Tapar con el caldero" / "Clap the pot over"). The rat is gone, and what it carried goes into that player's inventory (what does not fit falls where it stood). With anything else in hand, or nothing, there is no prompt and the host refuses the interaction.

No other island stands them, and every other rule's posts are where they were before this rule was added. With exactly 1 player nothing differs: one player traps them alone with the pot, and keeps food in tins or in the pack.

#### Scenario: Rats by the hull
- **GIVEN** island 5 of `wreck_freighter` built for a 1-player run, offline, for each of run seeds 1 to 40
- **WHEN** its creature posts are placed
- **THEN** three or four rats stand within 4 tiles of the hull, on land, more than a tile from each other, and every other rule's posts are the ones the island stands without this rule

#### Scenario: Only on the shipwreck reef
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a reef, a rocky key, a mangrove, a storm key, a lighthouse key or the final sandbar
- **THEN** no rat stands on them, and their posts are where they were before the rule

#### Scenario: Solo, food by the hull by day
- **GIVEN** exactly one offline player on the shipwreck reef by day, far from the hull, and a coconut lying on a rat's nest
- **WHEN** 32 s pass
- **THEN** the coconut is gone, a rat carries it, and the galley's tins lie where they were

#### Scenario: Solo, and by night
- **GIVEN** the same at night
- **WHEN** 32 s pass
- **THEN** the coconut is gone and the tins are where they were

#### Scenario: A tin is never taken
- **GIVEN** a rat beside a pick-up of 3 tins of canned food
- **WHEN** 120 s pass
- **THEN** the pick-up still holds 3 tins

#### Scenario: Food beyond its prowl is left
- **GIVEN** a rat and a pick-up of coconuts 11 tiles from its nest
- **WHEN** 180 s pass
- **THEN** the pick-up still holds its coconuts, and the rat was never more than 7.5 tiles from its nest

#### Scenario: Solo, the pot traps a rat
- **GIVEN** exactly one offline player holding the galley's caldero beside a rat that carries a coconut
- **WHEN** they hold interact on it
- **THEN** the rat is gone, the coconut is in their inventory, and the caldero is still in their hand

#### Scenario: Bare hands trap nothing
- **GIVEN** exactly one offline player with nothing in hand, or a coconut, beside a rat
- **WHEN** they look at it
- **THEN** no prompt is offered, and an interaction the host receives anyway changes nothing

#### Scenario: Every peer sees the theft and the trap
- **GIVEN** a host and a client on the shipwreck reef by day
- **WHEN** a host rat takes a coconut, and then the host traps a rat under the caldero the client's player holds
- **THEN** the client sees the rats where the host's are, the coconut gone, and one rat fewer
