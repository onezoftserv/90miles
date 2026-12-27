## MODIFIED Requirements

### Requirement: A phone gets a frame and a computer does not
On a phone the program SHALL start in a frame that holds the same shell a computer runs, in a picture of exactly 640×360, centred, with the touch controls drawn at the screen's own resolution. The picture SHALL have the largest whole-number scale that fits, or all of the screen where that is a tenth larger or more, with its dots kept even. On a computer the frame SHALL NOT be loaded, and nothing it brings SHALL change how the game looks, sounds or plays.

#### Scenario: A wide phone
- **GIVEN** a screen of 2400×1080
- **THEN** the picture is drawn three times as big in the middle and 80 of its pixels are free at each side for the controls

#### Scenario: A screen between two whole numbers
- **GIVEN** a screen of 2992×1344
- **THEN** the picture is as tall as the screen, about 80 of its pixels are free at each side, and a tap lands on what is under the finger

#### Scenario: Alone on such a phone
- **GIVEN** exactly 1 player on it, with no network
- **WHEN** they start a run, walk and pick a slot with fingers
- **THEN** each does what it does on any other phone

#### Scenario: A computer
- **WHEN** the game starts on Windows
- **THEN** the shell is the main scene, and prompts and keys are the ones they were
