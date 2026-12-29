## ADDED Requirements

### Requirement: A slow computer is spared
A computer that draws fewer than 50 pictures a second for 8 seconds in a row of play SHALL, until the game is closed, bring what only tells the player something and waits for no button up to date at least every second picture, with no time lost. Its world SHALL go on taking 60 steps a second. A computer that keeps up SHALL look as it did.

#### Scenario: A slow computer, alone
- **GIVEN** exactly 1 player in a run, with no network
- **WHEN** their computer draws 30 pictures a second for 10 seconds of play
- **THEN** the sounds and the bars are looked at in every other picture, each told the time of both, until the game is closed

#### Scenario: One that keeps up, alone
- **GIVEN** exactly 1 player in a run
- **WHEN** their computer draws 60 pictures a second
- **THEN** everything is looked at in every picture

### Requirement: Only play tells a slow computer
Menus, the pause, loads, fades, a night slept through and a window behind another SHALL NOT count as play when a computer is measured. A screen that itself shows fewer than 50 pictures a second SHALL NOT make its computer a slow one.

#### Scenario: A hard moment
- **WHEN** it draws 20 pictures a second for 6 seconds and then a menu opens
- **THEN** nothing changes

#### Scenario: A screen that shows 30, alone
- **GIVEN** exactly 1 player in a run on a screen that shows 30 pictures a second
- **WHEN** they play for a minute
- **THEN** everything is looked at in every picture
