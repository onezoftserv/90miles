## ADDED Requirements

### Requirement: A phone gets a frame and a computer does not
On a phone the program SHALL start in a frame that holds the same shell a computer runs, in a picture of exactly 640×360 at a whole-number scale, centred, with the touch controls drawn at the screen's own resolution. On a computer the frame SHALL NOT be loaded, and nothing it brings SHALL change how the game looks, sounds or plays.

#### Scenario: A wide phone
- **GIVEN** a screen of 2400×1080
- **THEN** the picture is drawn three times as big in the middle and 80 of its pixels are free at each side for the controls

#### Scenario: A computer
- **WHEN** the game starts on Windows
- **THEN** the shell is the main scene, and prompts and keys are the ones they were

### Requirement: Two thumbs play a run
The controls SHALL be a stick and buttons that stand for the gamepad's inputs. The stick SHALL walk, and run when pushed well past its ring. Both SHALL be in reach of a thumb in every direction from where the stick rests. A tap on the crouch button SHALL last until the next, whatever opens and closes between them. A tap SHALL count however short it is.

#### Scenario: Alone
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they start a run, walk, pick a slot with the other hand, crouch, make something at the bench and look at the map, all with fingers
- **THEN** each does what the same input does on a gamepad, and the run can be finished and won

#### Scenario: A thumb on the stick
- **WHEN** one thumb walks and the other taps a slot
- **THEN** the slot is picked and the player goes on walking

#### Scenario: Hidden and looking at the map
- **GIVEN** a player who tapped crouch
- **WHEN** they open and close the map, a note or the menu
- **THEN** they are still crouched

#### Scenario: The phone turned round
- **WHEN** the phone is turned so that its camera hole is at the other side
- **THEN** within a second no button is under the hole

### Requirement: Only the buttons that mean something
The glass SHALL show the whole set in play; the hand, the arrows a window reads and back while one is open; back alone in a menu, and not where there is nothing to go back to. The words on screen SHALL name a button by the picture on it.

#### Scenario: What a button would do
- **WHEN** nothing is in reach of the hand
- **THEN** its button is dim, and pressing it does what the same button does on a gamepad

### Requirement: Fingers press the game's own screens
A finger that lands on no control SHALL act as a pointer on the picture, and a tap up to 14 of the picture's pixels beside a button SHALL press it. A button that cannot be pressed now SHALL take the taps on it and do nothing, and one that a window covers SHALL take none. A tap beside an open list SHALL only close it. Choosing an oficio or a recipe SHALL take two taps, the first of which shows it. The phone's keyboard SHALL come only when a text field is tapped.

#### Scenario: Reading before choosing
- **WHEN** a player taps an oficio that is not the one they have
- **THEN** its story shows and the heading says to tap again, and only the second tap starts the run

### Requirement: The phone's own habits
The phone's back SHALL close what is open, leave a lobby or a summary as its own button does and, in play, open the run's menu; it SHALL NOT end the program. Alone, that menu SHALL stop the run as on a computer. When the app is left, every held control SHALL be let go, a run played alone SHALL be paused, and the run SHALL be written so it can be gone on with if the phone ends the program.

#### Scenario: A call in the middle of a run
- **GIVEN** exactly 1 player in a run with a thumb on the stick
- **WHEN** another app comes to the front and the player returns
- **THEN** the run waits in its menu and nobody is walking

#### Scenario: The phone ended the game
- **WHEN** the program is started again
- **THEN** the title offers to go on with the run

### Requirement: A phone and a computer play together
A phone's copy and a computer's copy of the same commit SHALL be able to play one run, with the same messages.

#### Scenario: Joining a friend's computer
- **WHEN** a phone joins a run hosted on a computer
- **THEN** its walking, crouching and quick chat are seen there

### Requirement: A phone's first launch
On its first launch on a phone the game SHALL use large letters and "one press instead of holding". What the player changes later SHALL stay.

#### Scenario: Changed by the player
- **GIVEN** a player who turned "one press" off
- **WHEN** the game starts again
- **THEN** it is still off
