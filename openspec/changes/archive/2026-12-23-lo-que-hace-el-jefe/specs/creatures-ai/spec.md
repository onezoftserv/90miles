## ADDED Requirements

### Requirement: A boss's bar says what that boss is doing
The line under a bodied boss's bar SHALL be that boss's own, taken from its data in the session's language by what every peer already holds: asleep, else about to hit, else its brain's state, else furious under half its health, else its usual line; a moment it has no line for falls to the next. El Viejo's SHALL say that he guards the boat, that his jaws are open (in the warning colour), that they have shut and it is time to hit or go, that he went hunting and the boat is alone, that he is coming back, that he was driven off, and that he sleeps. El Tigre's SHALL also warn, in that colour, while it circles a swimmer, that it is about to bite and where to hit it, and as it strikes. No two bosses share a line. The same for any party size and with exactly 1 player, offline.

#### Scenario: Solo beside the skiff
- **GIVEN** a 1-player run on the mangrove key, offline, with El Viejo lying by the skiff
- **WHEN** the player comes into his reach
- **THEN** the bar goes from "Cuida el bote: al que se arrima, lo muerde" to "¡Abrió la boca! ¡Échate pa'trás!", and to "Cerró la boca: dale ahora, o vete" once he has bitten

#### Scenario: Solo in the water with el tigre
- **GIVEN** a 1-player run on the shipwreck reef, offline, with the player swimming
- **WHEN** el tigre circles them, and then raises its fin to strike
- **THEN** the bar reads "Le da vueltas al que nada: ¡pa' la orilla!", then "¡Viene! ¡Dale en las agallas!"

#### Scenario: The boat is free
- **GIVEN** El Viejo gone hunting at dusk, with the player near him
- **WHEN** the bar shows
- **THEN** it reads "Se fue a cazar: el bote 'tá solo"

## MODIFIED Requirements

### Requirement: The boss bar sits under the HUD's rows
The bar a bodied boss shows near it SHALL be drawn below the clock, journey and objective rows and below the libreta's card under them, so it never covers them; while a card tall enough to cover it is up, it SHALL stand under that card. Its line SHALL fit one line of the small font. Speech bubbles, the interact prompt and the other marks over the world SHALL keep clear of it, and of the hurricane's bar, as they do of the HUD's windows.

#### Scenario: Solo, near el tigre
- **GIVEN** a 1-player run on island 5 within 18 tiles of el tigre, offline
- **WHEN** the boss bar shows
- **THEN** its title starts below the objective row and the libreta card, and "Milla 50 de 90" and the objective stay readable

#### Scenario: A tall card
- **GIVEN** a 1-player run in the hurricane, offline, and a libreta card of four lines on show
- **WHEN** the storm's bar is drawn
- **THEN** its title, bar and line are under the card
