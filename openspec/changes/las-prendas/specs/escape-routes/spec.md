# Spec Delta

## ADDED Requirements

### Requirement: The scorching calm's glare blinds the binoculars
In the scorching calm, from 10:00 to 16:00, a player SHALL NOT see out through binoculars unless they wear sunglasses (a worn item with glare protection). The binoculars swim SHALL be neither found nor started through the glare, and a refused start SHALL say why in the player's language, naming the sunglasses. Any other weather, and the calm outside that window, SHALL see as before. Solo alternative: none needed; one player waits for 16:00, a breeze, or wears the sunglasses.

#### Scenario: Solo, the glare and the sunglasses
- **GIVEN** exactly one offline player on the sandbar at 14:00 in the scorching calm, at full energy, holding binoculars
- **WHEN** they look out
- **THEN** no swim starts, it is not found, and they read "Con esta resolana no se ve na'. Hacen falta espejuelos."
- **WHEN** they put on sunglasses and look out again
- **THEN** the swim is found and they swim off

#### Scenario: Sunglasses in the bag do nothing
- **GIVEN** a player carrying sunglasses without wearing them in the calm's midday
- **THEN** the binoculars do not see

#### Scenario: Fefa sells a pair
- **WHEN** a player trades at Fefa's stall
- **THEN** one pair of sunglasses is on offer
