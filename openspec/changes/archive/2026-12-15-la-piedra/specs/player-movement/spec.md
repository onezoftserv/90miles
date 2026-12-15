## ADDED Requirements

### Requirement: Falling off a cliff
A player whose step takes them from a cliff cell onto a water cell SHALL fall: the host takes `cliff_fall_health` (10) of their health once, with the cause `fall`, and the player is in the water, swimming. Every peer moves the body the same way; only the host harms it and counts the fall, and it tells every other peer, so the falling player's screen shows one line on the notice row and a splash, once a fall, however often a client replays its own steps; every peer sees the health it shows. A body that is down, captive, dragged or riding takes no step and never falls. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo walks off a cliff
- **GIVEN** a 1-player run, offline, a player with health 100 on a cliff cell beside deep water
- **WHEN** they walk off the cliff into the water
- **THEN** their health is 90, the cause recorded is `fall`, they are swimming, and walking along the cliff top harmed them nothing

#### Scenario: A client falls
- **GIVEN** a host and a client on the rocky key, the client's player on a cliff cell beside deep water
- **WHEN** the client's player walks off the cliff
- **THEN** the host takes 10 health from that player once, the client's screen shows the same health, and the client's notice row shows the fall line once
