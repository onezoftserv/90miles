## MODIFIED Requirements

### Requirement: Pisadas
The local player SHALL hear and see how far their own movement carries to the island's patrol. The distance is the one the patrol boat's own rule uses (`PatrolTriggers.movement_reach_tiles`, by which `water_spots` judges): the boat's `water_spot_radius_tiles` while swimming or floating with sight working, and nothing for a dive, for any movement on land, in a weather that disables sight, or on an island with no patrol; with several boats, the longest. Each stroke in the water plays a stroke, centred, at a level that runs from the data's quiet level (nothing carries) to its loud level (the movement carries as far as a noise the boat answers, `noise_alert_min_radius_tiles`). Whoever is drawn on their feet in the shallows plays a wet step for each stride in place of the strokes ("Wading is walked") and carries exactly as far: with either foot as loud to the ear as the stroke would be where it carries, and a walker's step where it does not. Each stride on land plays the step of the ground under the player ("Steps by ground"), centred, always under the loud level. Each step or stroke whose movement carries also draws a ripple at the player's feet that grows to exactly that distance and fades; a movement that does not carry draws none. A player keeping still while their movement carries (floating) ripples at the data's interval, with a stroke, or with no sound when they are drawn standing on their feet. The part of a stride walked so far SHALL be kept until the player has stood still for `stopped_s`, so steps and strokes are the same on a screen that draws faster than the simulation runs. A dead, downed, captive, taken, dragged or departed player makes no step, and neither does one who is still falling through the air. Each peer hears and sees only its own player's; one offline player gets it unchanged.

#### Scenario: Solo swims near the patrol's island
- **GIVEN** one offline player on the sandbar, whose patrol boat has a water radius of 6 tiles and answers noises of 8 tiles
- **WHEN** they swim 2.5 tiles
- **THEN** two strokes play, louder than any step on land (three quarters of the way from quiet to loud), and each draws a ripple that grows to 96 px

#### Scenario: Solo wades near the patrol's island
- **GIVEN** the same player with the water to their knees
- **WHEN** they walk along the shore, and then stand still for five seconds
- **THEN** each step is as loud as a stroke there and draws a ripple that grows to 96 px
- **AND** while they stand the ripple goes on every 1.6 s, and no step and no stroke is heard

#### Scenario: Diving, land and fog
- **GIVEN** the same player
- **WHEN** they dive 2.5 tiles, or swim in a weather that disables sight
- **THEN** every stroke plays at the quiet level and no ripple is drawn
- **AND** walking, running or crouching 2 tiles draws none either

#### Scenario: The ring is the boat's rule
- **GIVEN** any movement and weather
- **WHEN** a boat in sight is just inside the ripple's reach, and when it is just outside
- **THEN** the boat's water rule spots the player in the first case, when there is a ripple at all, and never in the second

#### Scenario: Retuning the boat retunes the cue
- **GIVEN** the patrol's data changed to a water radius of 3 tiles and a noise radius of 12
- **WHEN** the player swims
- **THEN** the ripple reaches 3 tiles and the stroke plays a quarter of the way from quiet to loud

#### Scenario: Solo, a fast screen
- **GIVEN** one offline player whose screen draws four pictures for each step of the simulation
- **WHEN** they walk six tiles
- **THEN** they hear as many steps as on a screen that draws one
