# Spec Delta

## ADDED Requirements

### Requirement: Thrown flare
The flare SHALL be a one-use item whose use throws it: the host takes it from the thrower and puts a burning flare where it lands, which is the farthest point that is not water on the line from the thrower `radius_tiles` along the way their body last moved (down before it ever moved); with no such point it lands at the thrower's feet when they stand on dry ground and is lost when they do not. It burns `duration_s` (times `wet_burn_mult` as fast under a weather that puts fires out) and then goes. No more than `max_burning` burn at once; one more is refused where it would land. The client sends only the use; every peer shows the flare where the host put it. One offline player throws it alone.

#### Scenario: Solo throws a flare along the beach
- **GIVEN** one offline player facing east on a beach with 14 dry tiles ahead, carrying one flare
- **WHEN** they use it
- **THEN** they carry none, a flare burns 7 tiles east of them, and after 40 s it is gone

#### Scenario: The sea ahead
- **GIVEN** the same player 2.5 tiles from the water's edge, facing it
- **WHEN** they throw
- **THEN** the flare lands on the last dry point before the water

#### Scenario: A client throws
- **GIVEN** a host and a client whose player carries a flare
- **WHEN** the client uses it
- **THEN** the host works out the landing, and both peers show the flare burning there
