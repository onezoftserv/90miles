# Spec Delta

## ADDED Requirements

### Requirement: The lionfish
A lionfish (`pez_leon`, `docs/BESTIARY.md` #19) SHALL be a static hazard in the water: it never moves, it is always visible, and a player within 0.55 tiles of it, wading or swimming (see "Hazards in the water column"), takes 15 damage and thirst drains ×1.5 for 60 s; then it bristles for 4 s, during which that player is not touched again. It has 6 health, so one spear blow (12 damage, 2 tiles' reach) kills it from outside its touch, and it drops one raw fish when it dies. Only the host runs it; one offline player is the host.

#### Scenario: Solo, swimming into a lionfish
- **GIVEN** exactly one offline player swimming in a hole's brackish ring, with a lionfish 0.4 tiles away
- **WHEN** the next tick runs
- **THEN** the player loses 15 health and their thirst drains ×1.5 for the next 60 s, and the lionfish bristles

#### Scenario: Solo, the spear from the rim
- **GIVEN** exactly one offline player on the rim holding the spear, with a lionfish 1.5 tiles away on the ring
- **WHEN** they strike it once
- **THEN** it dies, one raw fish lies where it was, and the player was never touched

### Requirement: Hazards in the water column
A static hazard whose data lives in deep water too (its domains name `DEEP`: the lionfish) SHALL touch a player swimming or diving on any water cell within its reach, as it touches a wader. A static hazard whose domains do not name `DEEP` (the urchins, the stingray, the fire ants, the scorpion) keeps the rule of the shallows: a swimmer in deeper water passes over it. The same holds for exactly 1 player.

#### Scenario: A lionfish in deep water touches a swimmer
- **GIVEN** a lionfish on a deep-water cell and one offline player swimming 0.3 tiles from it
- **WHEN** the next tick runs
- **THEN** the player is touched

#### Scenario: Urchins still pass under a swimmer in deep water
- **GIVEN** a field of urchins and one offline player swimming 0.3 tiles from it on a deep-water cell
- **WHEN** the next tick runs
- **THEN** the player is not touched

### Requirement: Water shut in by land is no one's sea
Water that is not joined to the grid's edge through water or mangrove roots (4 ways; the tide runs through the roots, so a pond behind them is the sea's, while a blue hole inside its rim or a pool in dry land is not) SHALL get nothing from the sea: a creature spawn rule that places its creatures by terrain away from any POI (the reef shark, the tiger shark, the barracudas, the patrol boats) takes no water cell there, and a route's carrier (the fishing boat, the dolphins, a granted boat) never floats there. The sea round the island and every inlet, channel and river open to it are unchanged, so an island with no shut-in water spawns and floats everything where it did. The same holds for exactly 1 player.

#### Scenario: No shark in the blue hole
- **GIVEN** a blue hole island and the reef shark's, the tiger shark's, the barracudas' and the patrol boats' spawn rules
- **WHEN** each rule's spawn cells are listed
- **THEN** none lies in the hole's deep disc or on its brackish ring

#### Scenario: A pond behind mangrove roots is the sea's
- **GIVEN** a pond of shallows joined to the sea only through a cell of mangrove roots
- **WHEN** the open sea is marked
- **THEN** the pond is open sea, and water shut in by dry land is not

#### Scenario: Solo, the fishing boat stays at sea
- **GIVEN** exactly one offline player on a blue hole island whose fishing boat is asked for from the hole's rim
- **WHEN** the boat's cell is chosen
- **THEN** it is shore water joined to the open sea, not the hole

