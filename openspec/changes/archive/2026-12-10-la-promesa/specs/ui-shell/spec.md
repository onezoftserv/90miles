# Spec Delta

## ADDED Requirements

### Requirement: Promise mark
The HUD's Salud row SHALL show a promise without a new row, a word or a number: the part of the bar above the player's maximum Salud is drawn dark, and a small candle stands in it, lit while a promise is owed and out once it was kept. The mark follows the meters the HUD shows (the local player's, or the watched teammate's for a spectator) from synced state. The player who made the promise SHALL read one line on the notice row when it is made and one when it is kept, in the game's language. Solo and co-op show the same mark.

#### Scenario: The mark appears and goes out
- **GIVEN** one offline player with no promise
- **WHEN** they make the promise, and later it is kept
- **THEN** first the bar's last fifth is dark with a lit candle in it; after it is kept the candle is out and the dark part stays

#### Scenario: A client sees their own mark
- **GIVEN** a client whose player made a promise on the host
- **WHEN** the state arrives
- **THEN** the client's Salud row shows the dark part and the lit candle
