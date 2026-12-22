# Spec delta: guardacostas-stealth

## ADDED Requirements

### Requirement: Steps by ground
The local player SHALL hear their own steps on land, loud enough to be heard over the island's beds, and each ground SHALL have its own: sand, rock, brush and leaf litter, mangrove mud, the wet reef flat, planks and steel. One foot follows the other, the second a little softer and lower. A crouched or crawling step is the softest and a running one the loudest. The ground is the live one, tide included. The sound, the level and the map from ground to sound are data; a ground with none plays the sand's. Nothing is written to the body or the session. One offline player gets it unchanged.

#### Scenario: Solo walks from the beach to the mangrove
- **GIVEN** one offline player
- **WHEN** they walk two tiles on each of sand, rock, brush, mud, reef flat, planks and steel
- **THEN** one step plays a stride, both feet with the same sound, and the seven grounds have seven different sounds

#### Scenario: The gait sets the level
- **GIVEN** the same player on rock
- **WHEN** they crouch, walk and run
- **THEN** each is louder than the one before, all are under the level of a movement the patrol answers, and no ripple is drawn

## MODIFIED Requirements

### Requirement: Pisadas
The local player SHALL hear and see how far their own movement carries to the island's patrol. The distance is the one the patrol boat's own rule uses (`PatrolTriggers.movement_reach_tiles`, by which `water_spots` judges): the boat's `water_spot_radius_tiles` while swimming or floating with sight working, and nothing for a dive, for any movement on land, in a weather that disables sight, or on an island with no patrol; with several boats, the longest. Each stroke in the water plays a stroke, centred, at a level that runs from the data's quiet level (nothing carries) to its loud level (the movement carries as far as a noise the boat answers, `noise_alert_min_radius_tiles`). Each stride on land plays the step of the ground under the player ("Steps by ground"), centred, always under the loud level. Each step or stroke whose movement carries also draws a ripple at the player's feet that grows to exactly that distance and fades; a movement that does not carry draws none. A player keeping still while their movement carries (floating) ripples at the data's interval. A dead, downed, captive, taken, dragged or departed player makes no step. Each peer hears and sees only its own player's; one offline player gets it unchanged.

#### Scenario: Solo swims near the patrol's island
- **GIVEN** one offline player on the sandbar, whose patrol boat has a water radius of 6 tiles and answers noises of 8 tiles
- **WHEN** they swim 2.5 tiles
- **THEN** two strokes play, louder than any step on land (three quarters of the way from quiet to loud), and each draws a ripple that grows to 96 px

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
