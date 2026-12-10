# Spec Delta

## ADDED Requirements

### Requirement: Spoilage
An item with `spoil_s` above 0 SHALL spoil while a player carries it: each stack keeps one freshness, `spoil_s` seconds when it enters an inventory fresh, counted down by the host for every carried stack on the island and at sea. A stack with less than the tuning's share left (40 %) is pasado, and at 0 it is podrido; it stays in its slot. A unit added to a stack averages its freshness with the stack's, by count; a unit handed to a teammate keeps the stack's freshness. Eating pasado food SHALL give the tuning's share (half) of each meter gain at once, podrido a quarter and the tuning's harm (12 health over 20 s). An item whose `spoil_s` is 0 never changes. The host's freshness of each stack SHALL reach every peer with the inventory, in whole percent, and SHALL be unchanged by travel between islands. Solo: one offline player's food spoils and is eaten by the same rules.

#### Scenario: Solo food turns
- **GIVEN** one offline player carrying 1 raw fish (900 s)
- **WHEN** 541 s pass
- **THEN** the stack is pasado, and eating it gives 15 hunger instead of 30

#### Scenario: Rotten food harms
- **GIVEN** one offline player with hunger 10 carrying raw fish with no freshness left
- **WHEN** they eat it
- **THEN** hunger rises by 7.5 and over the next 20 s they lose 12 health

#### Scenario: It spoils at sea
- **GIVEN** a player on a crossing carrying a fresh lobster
- **WHEN** 10 s pass
- **THEN** the lobster has 10 s less freshness

#### Scenario: A client sees the host's freshness
- **GIVEN** a host and a client who carries 2 raw fish
- **WHEN** the host's stack turns pasado, then podrido
- **THEN** the client's copy of the stack is pasado, then podrido

### Requirement: Salting
The salt item SHALL have one use per raw catch it salts (fish, lobster, crab): with that catch carried, a 4 s use takes one unit of it and one salt and gives one salted catch (`pescado_salao`), which never spoils. With none of them carried the use is refused, naming the missing fish. It needs no bench and no fire. Solo: one offline player salts alone.

#### Scenario: Solo salts a lobster on a reef
- **GIVEN** one offline player on a reef carrying 2 salt and 1 lobster
- **WHEN** they use the salt
- **THEN** they carry 1 salt, no lobster and 1 salted catch, which is still fresh 5000 s later

### Requirement: Ground craft in hand
A ground recipe that lists `ground_in_hand_ids` SHALL be offered only while one of those items is the item in the player's hand (the selected slot), and SHALL be tried before the ground recipes that list none. A ground recipe that lists none is offered as before, whatever is in hand, when no in-hand recipe can be made.

#### Scenario: Wood alone offers no rack
- **GIVEN** one offline player on a beach carrying 2 driftwood, with nothing in hand
- **WHEN** the ground craft point is asked
- **THEN** it offers nothing; with 2 raw fish in hand it offers the drying rack

### Requirement: Drying rack
The drying rack (`tendedero.tres`) SHALL be a ground recipe: 2 driftwood, 6 s, offered while raw fish, lobster or crab is in the player's hand, on any land, with no bench. A player with an item that dries (`dries_into`) in hand SHALL hang that stack on it by interacting, up to the tuning's 4 units of one item. While it is day and no wet weather (the squall) falls, the hung food dries for the item's `dry_time_s`; adding more restarts that time. Night and rain SHALL NOT dry it. What hangs keeps spoiling until it is dry, and food that rots first never dries. A player with nothing to hang takes what hangs: the dried item once dry, else the food as it is. The rack's item, count and dried state SHALL reach every client. Solo: one offline player builds, hangs and collects alone.

#### Scenario: Solo dries the catch on a reef
- **GIVEN** one offline player on a reef with no workbench, carrying 2 driftwood and 2 raw fish in hand
- **WHEN** they hold interact 6 s, hang the fish, and 180 s of clear day pass
- **THEN** the rack holds 2 dried fish, and taking them gives 2 salted catch

#### Scenario: Night and rain do not dry
- **GIVEN** a rack with 2 raw fish hung
- **WHEN** 180 s of night pass, then 180 s of day under a squall
- **THEN** the fish is not dry
