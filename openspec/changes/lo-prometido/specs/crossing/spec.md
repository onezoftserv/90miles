## MODIFIED Requirements

### Requirement: A broken raft floats once more
While a raft's shared deck lies broken (not a boat, a board or a swimmers' route), a rider in the water who is alive and carries `refloat_item` (driftwood) SHALL be offered "Reflotar la balsa" at the sunk deck when they and the friends in the water whose line is up carry `refloat_count` (2) of it between them; the host tells every peer how many there are. Holding interact for `refloat_hold_s` (4 s) makes the host take the 2 pieces, theirs first and then their friends', and float the raft again at `refloat_integrity` (20, never above its maximum): its deck is back under the riders with its toldo's shade and no leaks, nobody clings to its tubes any more, and riders climb aboard as usual. A raft floats again once a crossing; a second break is final. Driftwood a swimmer takes from the flotsam counts. When the raft breaks and can float again, the crossing's line says how ("¡Se desbarató la balsa! Vuelve con 2 maderas y flota, una vez na' más.") for twice a warning line's time, or for one to whoever is about to drown and has not the wood ("Drowning is named in time"); a rider alone who has not the wood reads instead how much they lack and to swim ("¡Se desbarató la balsa! Te falta madera pa' reflotarla (2). ¡A nadar!"); when it floats, the line says so ("¡Flota otra vez! Súbete, que no aguanta mucho."). Clients float the raft when the host's vessel value comes back above 0, and a joiner's snapshot carries whether the raft was floated already. Values live in `crossing_tuning.tres`. Solo: the lone rider floats the raft with their own wood and climbs back alone.

#### Scenario: Solo rider floats the raft
- GIVEN a 1-player run whose raft broke at sea, its rider in the water carrying 3 driftwood
- WHEN the rider holds interact for 4 s at the sunk deck
- THEN the raft floats at integrity 20, the rider carries 1 driftwood, the deck stands again, and a 3 s hold at its edge brings the rider aboard

#### Scenario: Not enough wood
- GIVEN a broken raft whose only rider in the water carries 1 driftwood
- WHEN the rider holds interact at the sunk deck
- THEN no re-float is offered, the raft stays broken and the rider keeps the piece, and the line at the break said "Te falta madera pa' reflotarla (1)"

#### Scenario: Wood from the sea
- GIVEN a broken raft whose rider in the water carries 1 driftwood
- WHEN a driftwood piece drifts by and the swimmer touches it, and then holds interact for 4 s at the deck
- THEN the swimmer took the piece and the raft floats again

#### Scenario: Only a raft
- GIVEN a broken fishing boat, a swimmers' route and a sunk board, each with a rider carrying 2 driftwood
- WHEN the crossing runs on
- THEN none of them is offered a re-float

#### Scenario: Both peers see it
- GIVEN a host and a client whose raft broke at sea, the client in the water with 2 driftwood
- WHEN the client holds interact for 4 s at the sunk deck
- THEN the host floats the raft at 20 and takes the client's wood, and the client shows the deck back and the raft floated once

#### Scenario: A joiner after a second break
- GIVEN a raft floated once that broke again
- WHEN a player joins mid-crossing
- THEN the joiner's raft is broken, floated once already, and offers no re-float

#### Scenario: A piece each
- **GIVEN** two friends in the water beside their broken raft, with 1 driftwood each
- **WHEN** either holds interact for 4 s at the sunk deck
- **THEN** the raft floats and neither has any driftwood left

### Requirement: Drowning is named in time
A rider in the water whose strength lasts 8 s or less (`drown_lead_s`, at the rate the water takes it from them there, with what they float on) SHALL read so on the crossing's danger line: "¡Súbete ya, que sin fuerza te ahogas!", before any other line, while there is a deck or a board to climb; and "Casi sin fuerza. En cero, te ahogas." when there is none, as one call among the others, the newest first. At 0 strength, while the water takes their health, the line SHALL say before anything else that they are drowning ("¡Te ahogas! ¡Súbete!", or "¡Te ahogas! ¡Agárrate de lo que sea!" with nothing to climb); only a rider who can float the broken raft again, with their own wood or with a piece of it and the rest in the bags of friends in the water, reads how to do that first. A worn life vest drowns nobody and says nothing, and nobody who is down reads any of it. Each rider reads their own, on their own peer. With exactly 1 player, offline, the same.

#### Scenario: Solo, running out
- **GIVEN** a lone rider in the water beside their raft whose strength lasts 7 s
- **WHEN** the crossing's line is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", with time to climb twice over

#### Scenario: Solo, no deck left
- **GIVEN** the same rider with no wood, thrown in with 10 energy as the raft breaks
- **WHEN** the line is drawn
- **THEN** it says "¡Te ahogas! ¡Agárrate de lo que sea!" and not that the raft broke

#### Scenario: A client's own strength
- **GIVEN** a host aboard and a client in the water with 0 energy
- **WHEN** both read their line
- **THEN** the client reads that they are drowning, and the host does not
