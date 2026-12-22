## ADDED Requirements

### Requirement: The fisherman's boat
On a crossing whose plan holds a fisherman beat, every peer SHALL see his boat: from 8 s (data) before the beat it comes from the west, unlit; from the beat it holds ahead of the vessel with his line on it; when his last page comes up it lets go and leaves east within 6 s (data). Its place SHALL be worked out from the plan and the crossing clock, so nothing is sent. It is drawing only. Solo: one offline player sees the same.

#### Scenario: Solo, he comes, tows and leaves
- **GIVEN** one offline player on a Strait with the fisherman's beat
- **WHEN** the crossing reaches the beat
- **THEN** his boat lies ahead of the deck with a line from its stern to the vessel
- **AND** by the reef line it is gone

#### Scenario: Without him
- **GIVEN** a crossing with no fisherman beat
- **WHEN** it runs
- **THEN** no boat is drawn
