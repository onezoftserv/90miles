## ADDED Requirements

### Requirement: The map under fingers
On a phone, the map page SHALL open with all that is known of the island in sight, as near as that allows. One finger SHALL drag it, never past its edge. Two fingers SHALL bring it nearer or farther round what is between them, and "+" and "-" round the middle, from the whole island in sight to 12 pixels a cell. Each cell SHALL always take a whole number of pixels. On a computer the page SHALL be as before.

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a player alone on a phone who has just landed
- **WHEN** they open the map
- **THEN** the ground they have seen fills the middle of the chart, and "-" shows how much is left

#### Scenario: Two fingers
- **WHEN** two fingers land on the chart and move apart to twice as far
- **THEN** the cells are twice as large, and the place that was between the fingers still is

#### Scenario: A slow finger
- **WHEN** one finger drags the chart by less than a pixel at a time
- **THEN** the chart goes as far as the finger does

### Requirement: What the marks are
On a phone, the map's list SHALL name in large letters each kind of mark that is on the chart, and no other. A tap on a name or on a mark SHALL ring every mark of its kind and light its name, and the same tap again SHALL put them out. When none of that kind is in sight, the nearest to the middle SHALL come into sight.

#### Scenario: Where was the raft
- **GIVEN** a player alone with the map near and the raft out of sight
- **WHEN** they tap "Balsa"
- **THEN** the chart moves to the raft, with a ring round it
