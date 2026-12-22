## ADDED Requirements

### Requirement: Under a ship's deck
The floor of a ship's rooms (sound plate or rotten) SHALL be shade and a roof: heat falls there as in any shade, no sunstroke or sunburn builds, rain and the hurricane do not reach a player, and a siesta can be taken. A hole where a plate gave way and a flooded room are water. A steel deck open to the sky is not shade. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo, noon in the galley
- **GIVEN** one offline player with heat 60 in the freighter's galley at 12:00 in clear weather
- **WHEN** 40 s pass
- **THEN** heat is 30, and on the shore beside her it would have climbed

#### Scenario: Rain on the ship
- **GIVEN** one offline player, soaked, in the freighter's cabin
- **WHEN** a squall's rain falls
- **THEN** they dry as in any shade

#### Scenario: Siesta aboard
- **GIVEN** one offline player in the galley at 12:40
- **WHEN** they press rest
- **THEN** they lie down for the siesta
