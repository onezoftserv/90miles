## ADDED Requirements

### Requirement: The friends and the buttons under them
On a phone whose glass the picture fills, the menu, map, rest and chat buttons SHALL stand under the window of three friends in large letters, clear of it and of every other button. With exactly 1 player there is no such window and the buttons stand in the same place.

#### Scenario: Three friends on a 16:9 phone
- **GIVEN** a 16:9 phone with large letters and three friends in the party
- **WHEN** the run shows
- **THEN** none of the four buttons touches the friends' window

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, on a 16:9 phone
- **WHEN** the run shows
- **THEN** the four buttons are where they are with friends
