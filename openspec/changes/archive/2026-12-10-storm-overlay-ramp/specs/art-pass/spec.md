# Spec Delta

## ADDED Requirements

### Requirement: The squall builds on screen
Every scene that tints its world SHALL show the squall's build-up, drawn under the tint from the sky state every peer already has: nothing in a clear sky; a thin grey veil and a few wind streaks while a squall is forecast; through the warning the veil and the wind growing in the tuning's whole steps, never falling back, with a light rain near its end; while the squall falls its own tint and rain as before, with the wind at its most and no veil; and after it ends, on a screen that saw it fall, the veil and a light rain stepping back out to nothing over the tuning's time. A screen that did not see the squall fall, and a warning that comes to nothing, show no passing. Every number is in `storm_ramp.tres`. It only draws: the sky, its tint and the simulation are never changed, and nothing is sent. One offline player sees all of it.

#### Scenario: Build, blow and back out
- **GIVEN** one offline player's screen in a clear sky
- **WHEN** a squall is forecast, then warned, then nearly due, then falls, then ends
- **THEN** the overlay is nothing, then a thin veil with wind and no rain, then a darker veil, then darker still with a light rain, then no veil under the squall's own rain, then a lingering veil and light rain that are gone after the passing time

#### Scenario: Whole steps
- **GIVEN** the shipped tuning
- **WHEN** the warning runs from start to end
- **THEN** the strength takes exactly the tuning's number of values, each higher than the last

#### Scenario: The sky is untouched
- **GIVEN** the overlay stepped through a whole squall
- **WHEN** the sky's state and tint are read
- **THEN** they are what the weather alone made them

### Requirement: Shelter thins the storm
While the viewed player's cell is shaded (a roof, a canopy, the raft's toldo), everything the build-up overlay draws and the squall's own rain SHALL be drawn at the tuning's share of themselves, reached over the tuning's ease time, and return to whole when the player steps out. With "Reducir destellos" on, no wind streak is drawn and the thinning is immediate. Drawing only.

#### Scenario: Under the hut
- **GIVEN** one offline player in a squall
- **WHEN** they step under cover and then out again
- **THEN** the rain and the wind thin to the tuning's share, and are whole again in the open

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a squall
- **WHEN** the overlay is drawn and the player steps under cover
- **THEN** no streak is drawn and the thinning is at once
