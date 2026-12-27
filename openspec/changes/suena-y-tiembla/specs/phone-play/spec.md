## ADDED Requirements

### Requirement: A called player's phone shakes
While a phone shows the window that asks whether its player is still there (ui-shell "Called back to the game"), the phone SHALL shake for half a second with each stroke of the bell, unless "Vibración" is off. It is the phone that shakes also when it is played with a gamepad or with keys, which nobody holds then: the one exception to "The phone shakes". A computer only rings.

#### Scenario: On a table
- **GIVEN** a phone nobody holds, and friends who ask to go on
- **WHEN** the bell rings
- **THEN** the phone shakes for half a second, and again with each stroke

#### Scenario: Played with a gamepad
- **GIVEN** a phone played with a gamepad, both left on the table
- **WHEN** the bell rings
- **THEN** the phone shakes

#### Scenario: No shaking, please
- **GIVEN** "Vibración" off
- **WHEN** the bell rings
- **THEN** the phone lies still

#### Scenario: Alone
- **GIVEN** exactly 1 player on a phone
- **WHEN** they leave it alone for an hour
- **THEN** nobody calls them and nothing shakes
