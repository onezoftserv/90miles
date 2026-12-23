## MODIFIED Requirements

### Requirement: Changing ground drawn without a freeze
When the ground of an island changes under the party (the day's tide, the king tide, the hurricane's surge, the final bar's flood), what is drawn SHALL be worked out off the main thread, SHALL differ in no tile or mask from drawing the whole ground again, and SHALL replace the old picture in one step when it is ready. The ground that rules read changes at once, whatever is drawn. The next island's drawing SHALL be worked out with the island, before the party lands on it. An island that is built again with the same ground SHALL be drawn from what was worked out for it before, while it is among the last kept.

#### Scenario: The tide goes out for one offline player
- **GIVEN** one offline player on the coast cay at high tide
- **WHEN** the tide turns
- **THEN** the band is land to their feet at once, no frame waits for the drawing, and within a moment the band is drawn as beach with its foam, the same as if the whole island had been drawn again

#### Scenario: Landing on a prepared island
- **GIVEN** the next island generated while the party was on this one
- **WHEN** the party lands
- **THEN** its ground is drawn from what was worked out then

#### Scenario: An island that begins again for one offline player
- **GIVEN** one offline player whose island begins again after a capture
- **WHEN** it is built
- **THEN** its ground is drawn from what was worked out the first time, and a ground that differs in one row is worked out for itself
