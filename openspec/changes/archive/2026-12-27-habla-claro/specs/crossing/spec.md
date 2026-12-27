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

### Requirement: The cutter in other words
Both cutters SHALL have several ways to say each thing: at least eight hails for the sweep and three each to close in, to take the riders aboard, and for the riders to tell how a pass ended (gone by, lost in the dark, kept in port by a squall). The first is the plain one. On each pass each rider's own game SHALL show, as each line first comes up, the first way they have not read, in this run or an earlier one of their profile, then the one read longest ago, and keep it while it shows. The first hail of a pass SHALL always be the plain one, which says who is calling; the others take turns after it. The riders' orders (who comes, from which side, that they were seen) keep one wording. The loudhailer speaks formally and the riders in Cuban, in Spanish and English, each line within the two rows of the crossing's line. Words only: the pass, its times and its sounds do not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two runs
- **GIVEN** a lone player whose first run met the cutter off the coast and lay flat under its light
- **WHEN** they meet it on their next run
- **THEN** it says who it is in the same words, goes on in words they have not read, and so do they when the light has gone by

#### Scenario: Solo, one hail at a time
- **GIVEN** a lone player under the sweep
- **WHEN** a hail is on the line
- **THEN** its words stay the same until the next one comes
