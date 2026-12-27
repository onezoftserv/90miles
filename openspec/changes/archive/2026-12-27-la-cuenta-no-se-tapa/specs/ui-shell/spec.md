## ADDED Requirements

### Requirement: A countdown is never covered
The weather window holds one text. While the hurricane is warned it SHALL read the hurricane's countdown, and while the final bar still has time left it SHALL read the tide's to a player who is on the island, whatever weather holds meanwhile. Only with nothing to count does it read the current weather's name, then the squall felt coming, the tide's last word, the norte and the wind that fills a sail. With exactly 1 player, offline, the lone player's window reads the same.

#### Scenario: Solo waits for the hurricane in fog
- **GIVEN** a 1-player run, offline, on the storm key in fog, with the hurricane 100 s away
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 1:40" and not "Neblina"

#### Scenario: Solo works on the last bar in a squall
- **GIVEN** a 1-player run, offline, on the final bar in a squall, with five of its six minutes left
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Marea 5:00", and "Turbonada" only once the bar has no time left
