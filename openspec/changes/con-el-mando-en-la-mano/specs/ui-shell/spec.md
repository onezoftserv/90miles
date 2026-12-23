## ADDED Requirements

### Requirement: The page with the keys follows the hand
The page that says how to play SHALL name the buttons of the device in use when it comes out, and SHALL be written again when the player changes device while it shows, keeping the time it has left.

#### Scenario: Solo, a controller picked up
- **GIVEN** one offline player who reads the page after starting on the keyboard
- **WHEN** they press a button of a controller
- **THEN** the page names the controller's buttons and goes on with its time

#### Scenario: Solo, before it comes out
- **GIVEN** one offline player whose page still waits behind the promise
- **WHEN** they change to a controller and the page comes out
- **THEN** it names the controller's buttons
