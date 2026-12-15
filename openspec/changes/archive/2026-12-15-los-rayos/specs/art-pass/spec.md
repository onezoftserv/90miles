## ADDED Requirements

### Requirement: Lightning on screen
Each peer SHALL draw a marked strike as a crackle on the ground at its spot, flickering for the whole tell, and a fallen one as a jagged bolt from the top of the view down to the spot, with a burst where it lands, for a fifth of a second. The bolt's jags come from the strike, so every peer draws the same bolt. The mark and the bolt are seen through the dark of the storm and the night. Drawing only.

#### Scenario: Marked and fallen
- **GIVEN** one offline player out in the hurricane
- **WHEN** a strike is marked at their feet and falls 1.5 s later
- **THEN** the crackle is drawn at their feet until the bolt falls, the bolt is drawn for 0.2 s, and then nothing is left

#### Scenario: The same bolt everywhere
- **GIVEN** a host and a client watching the same strike fall
- **WHEN** each draws the bolt
- **THEN** both draw the same jags

### Requirement: The flash and the thunder
When a bolt falls, each peer SHALL flash its whole screen white for a tenth of a second, fading out, and play the thunder crack at once, loud within the view and softer away from it. With "Reducir destellos" on, no full-screen white is drawn: the bolt and the crackle still are. Sound and drawing only: neither changes the simulation.

#### Scenario: Flash and crack
- **GIVEN** one offline player watching a bolt fall on screen
- **WHEN** it falls
- **THEN** the screen flashes white and fades within 0.1 s, and the thunder plays

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** a bolt falls on screen
- **THEN** no full-screen white is drawn, the bolt is drawn and the thunder plays
