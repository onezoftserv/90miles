## ADDED Requirements

### Requirement: The chain variant condition
A condition of kind `CHAIN_VARIANT_IS` SHALL hold when the island the actor is on is the variant of its chain that the condition names. On a standard island, and with no session or island keeper, it SHALL not hold; `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the standard lighthouse
- **GIVEN** one offline player on the standard lighthouse key
- **WHEN** `CHAIN_VARIANT_IS` `apagado` is checked for them
- **THEN** it does not hold, and on the dark lighthouse it does

### Requirement: A generator's start flag and variant
A generator's data MAY name a `start_flag`, the run flag the host sets when it is started, whatever the hour, and a `variant_id`, the only chain variant whose islands stand it. With neither it SHALL behave as before. Solo: data only.

#### Scenario: The lighthouse's lamp loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/lighthouse_tower.tres`
- **THEN** the tower names a lamp fed by the fuel jug, for the variant `apagado`, with the start flag `faro_prendido`, and the content check reports no errors
