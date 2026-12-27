## ADDED Requirements

### Requirement: A site goes before its bench
With a workbench's press due by "Interaction", a site ordered at a bench that lies within reach and that the player can put something in or build SHALL get the press instead, the nearest of several, so that the press after an order is the site's wherever within reach it was laid. One laid two cells off (ordered from right behind a bench under a roof) has to be walked to first, and until then the bench answers. With nothing the player can do there, and once it is built, the bench answers. The host and every client pick alike. The same with exactly 1 player, offline.

#### Scenario: Solo right against the first bench
- **GIVEN** one offline player with the fire's wood, right against the south side of the first cay's bench, who has just ordered a fire that was laid beside them
- **WHEN** they press interact again
- **THEN** the wood goes into the site and the crafting list stays shut

#### Scenario: Solo with nothing for the site
- **GIVEN** the same player with empty hands
- **WHEN** they press interact
- **THEN** the crafting list opens
