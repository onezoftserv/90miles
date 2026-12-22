## ADDED Requirements

### Requirement: The health still to be lost
The Salud bar SHALL draw the last part of its fill dark: the whole points of health that the bleeding, the draining statuses and the losses spread over time on that body will still take if nothing changes. Bleeding and draining statuses stop at 1 health, so they never owe that last point; a loss spread over time can owe the whole bar. The host works the number out and syncs it to every peer. A cure takes its share off at once. With exactly 1 player, offline, the bar shows the same and nothing is sent.

#### Scenario: Solo, a bite
- **GIVEN** one offline player at 100 health who starts bleeding (0.1 a second for 120 s)
- **WHEN** the HUD is drawn
- **THEN** the fill's last 12 points are dark, and none are once the bleeding ends

#### Scenario: Poison near death
- **GIVEN** one offline player at 10 health with a poison that would take 50
- **WHEN** the HUD is drawn
- **THEN** 9 points are dark and 1 stays bright

#### Scenario: A client's bar
- **GIVEN** a client poisoned on the host
- **WHEN** the state arrives
- **THEN** the client's Salud bar shows the host's number
