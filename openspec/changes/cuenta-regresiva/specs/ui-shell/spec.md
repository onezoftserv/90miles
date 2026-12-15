## ADDED Requirements

### Requirement: Status rows count down
The "Picao" row SHALL show the sting's synced time left out of the tuned sting time, and the "Envenenao" row the poison's synced time left out of the time its latest dose left, each bar emptying as the time runs out and starting full again when the status starts again. A status that is on with no time to count shows a full bar. With exactly 1 player, offline, the rows work the same.

#### Scenario: Solo sting halfway
- **GIVEN** a 1-player run, offline, whose player was stung 15 s ago with a 30 s sting time
- **WHEN** the HUD draws the "Picao" row
- **THEN** its bar is half full

#### Scenario: A second dose fills the bar
- **GIVEN** a solo player with 10 s left of a 40 s poison
- **WHEN** a 30 s dose lands
- **THEN** the "Envenenao" bar is full again and empties over 30 s
