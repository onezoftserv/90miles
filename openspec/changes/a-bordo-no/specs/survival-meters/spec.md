## MODIFIED Requirements

### Requirement: A wound is said
When bleeding, a sting, poison or sunstroke starts on a player, every peer SHALL put a line over that player that says it with what cures it and how else it passes, once an island for each, as soon as the player can speak and if it is still on. When the player carries an item that cures it, the line SHALL name that item instead, each time one starts, unless it is a plant the party has not identified, or on a crossing, where nothing in the bag can be used: there no line names a cure. Two that start together are said one after the other, the worst first. Feedback only: no harm, time or cure depends on it. Alone, the one player says it.

#### Scenario: Solo, bleeding with nothing for it
- **GIVEN** one offline player with an empty bag
- **WHEN** they start to bleed, stop, and bleed again on the same island
- **THEN** a line that names aloe and says the bleeding dries up on its own was shown once

#### Scenario: Solo, the cure in the bag
- **GIVEN** one offline player carrying aloe
- **WHEN** they start to bleed, on two occasions
- **THEN** each time a line says that they carry aloe

#### Scenario: Solo, bleeding on a crossing
- **GIVEN** one offline player on a crossing, carrying aloe
- **WHEN** they start to bleed
- **THEN** a line says so, that nothing out there stops it, and that it dries up on its own; in the water it says to get out of it

#### Scenario: Aloe does nothing for poison
- **GIVEN** one offline player carrying aloe and no noni
- **WHEN** they are poisoned
- **THEN** the line names noni, and not the aloe they carry

#### Scenario: An unnamed fruit is not given away
- **GIVEN** a player carrying a noni the party has not identified
- **WHEN** they are poisoned
- **THEN** no line says that they carry noni
