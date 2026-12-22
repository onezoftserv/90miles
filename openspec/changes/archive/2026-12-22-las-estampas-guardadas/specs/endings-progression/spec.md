# endings-progression delta

## ADDED Requirements

### Requirement: The endings' pictures kept
On the "Finales" side of the Recuerdos page the focused ending SHALL show its picture over the line on how it is reached: a read one its own place ("The ending's picture"), with the player in the look they picked and the company the ending's data names for the album; one not read yet, or with no picture, an empty page that tells nothing of it. The level and the record SHALL show only on the keepsakes' side, and the log SHALL stand under the endings' names. The pictures are drawing only, read nothing but the endings kept and the look, and are the same with exactly 1 player, offline.

#### Scenario: Solo, an ending read
- **GIVEN** one offline player whose profile has read *Solo*
- **WHEN** they focus *Solo* on "Finales"
- **THEN** its pay phone at dusk shows with one figure at it, in that player's look

#### Scenario: Solo, an ending not read
- **GIVEN** the same profile
- **WHEN** they focus an ending that reads "¿?"
- **THEN** an empty page shows in the picture's place, over how that ending is reached
