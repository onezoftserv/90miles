## ADDED Requirements

### Requirement: The phone shakes
On a phone, each sound that shakes a gamepad SHALL shake the phone instead, for no longer than it would shake the gamepad, and a softer one for less time. The box in Comodidad SHALL turn it off and on and SHALL name the phone. A computer SHALL shake only a gamepad in use.

#### Scenario: A blow
- **WHEN** a player on a phone is hit
- **THEN** the phone shakes once, for less than half a second

#### Scenario: Turned off
- **WHEN** the box is not ticked
- **THEN** nothing shakes

### Requirement: Words for a phone
On a phone no menu line and no HUD line that can be shown SHALL name a key, a keyboard, a gamepad, a mouse or this computer, in Spanish or in English. A computer SHALL read the same lines as before.

#### Scenario: Asleep
- **WHEN** a player on a phone sleeps, alone
- **THEN** the line says to tap to get up, and a tap anywhere does it without pressing what is under the finger

### Requirement: Time away is not played
The time a phone was away from the game SHALL NOT count in the length of a run it plays alone or hosts.

#### Scenario: A call of ten minutes
- **WHEN** a player alone is called one minute into the run and comes back after ten
- **THEN** the run is one minute long
