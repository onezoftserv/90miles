## ADDED Requirements

### Requirement: What lights up lights up where its picture has it
A light, a glow or a smoke that the game draws over a picture SHALL fall on the part of the picture it belongs to: the generator's bulb on the bulb painted under its roof and its smoke at the mouth of its chimney; the radio's dial, powered or on the air, on the dark window of the set in the cave's mouth, and its waves and notes at the tip of its aerial; the flame of the buoy's lamp behind that lamp's glass; the dark lighthouse's flame inside its lantern. The picture SHALL show each of them unlit. What burns SHALL not be darkened by the night's tint. Each peer draws it from the state it already has: nothing is sent, and no light's reach, no noise and no patrol reads it.

#### Scenario: The glass under the flame
- **GIVEN** the tracked pictures of the generator, the cave, the buoy's sign and the lighthouse
- **WHEN** the pixel under each light's place is read
- **THEN** it is the unlit glass of that lamp or dial

#### Scenario: One player starts the generator
- **GIVEN** one offline player at the hotel's generator with a jug of fuel
- **WHEN** it runs
- **THEN** its bulb burns, its smoke leaves its chimney, and it lights the hotel as far as before

### Requirement: What cooks, catches and is pried is drawn
What roasts over a fire SHALL hang on a spit, two forked sticks and a bar that stand while something is on it, each piece at its own icon's size. The pot on a raft's stove SHALL be the pot of the fire ashore, with its levels of broth. A creature tangled in a thrown net SHALL be drawn under a draped net of knotted cord, wide enough for it, whose leads lie at its feet wherever it is drawn. The freighter's plate SHALL show as many of its four nails as the share still in it, and lie slid off its hole with none. The pictures SHALL be own work painted by `tools/art/trastos.py`, which writes the same bytes on every run, in the master palette. Drawing only, on every peer, from the state already there.

#### Scenario: A solo player roasts a fish
- **GIVEN** one offline player at a lit fire with a raw fish in hand
- **WHEN** they put it on
- **THEN** a fish as big as in their bag hangs on a bar over the flame, and with nothing on it there is no spit

#### Scenario: A solo player nets a crab
- **GIVEN** one offline player and a crab
- **WHEN** the net falls on it
- **THEN** the small net is drawn over it with its leads at the crab's feet until it is free

#### Scenario: The last nail
- **GIVEN** the freighter's plate with nails left
- **WHEN** the last pull takes them
- **THEN** the plate is drawn slid off, with four empty holes
