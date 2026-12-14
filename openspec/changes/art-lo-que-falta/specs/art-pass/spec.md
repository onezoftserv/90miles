## ADDED Requirements

### Requirement: The last drawn shapes have frames
The tracks, the tide's cave chamber and mark post, a burning flare, a carried flame, the secret cay's glint and the broken compass SHALL each be drawn from frames of their own sheet, one still frame per look, in the master palette: the tracks by kind and the nearest of eight ways, the chamber dry and with the sea in, the post dry and wet with three warning ticks, the flare and the flame in two frames each, the glint small and full, and the compass's dial with sixteen needle frames. Water on the chamber and the post's wet line still grow a row at a time with the tide. Drawing never changes their state, and the same holds with exactly 1 player, offline.

#### Scenario: A track points the way
- **GIVEN** an ambush track whose trail runs north
- **WHEN** it is drawn
- **THEN** it draws `ambush_n`, a frame of the tracks sheet

#### Scenario: The needle turns
- **GIVEN** the broken compass
- **WHEN** its needle points south
- **THEN** it draws the dial and `needle_4`

#### Scenario: A solo player at night
- **GIVEN** a single offline player, a catch track, a burning flare and a lamp in hand
- **WHEN** they are drawn
- **THEN** each draws a frame of its own sheet and none of their state changes
