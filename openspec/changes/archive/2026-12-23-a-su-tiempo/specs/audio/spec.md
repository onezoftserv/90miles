## ADDED Requirements

### Requirement: A sound comes when what makes it is seen
Each peer SHALL play a swing's sound as its stroke crosses (`swing_lead_s` before it, for the sound to swell), by the way it goes through the air: `swing_fist` for a bare hand, `swing_thrust` for a spear, `throw_out` for a thing thrown and `swing` for the rest. The hurt and the death that a swing causes SHALL wait until its blow is seen to land, and with no swing under way there they SHALL be heard at once. These sounds SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a machete and a crab
- **GIVEN** one offline player beside a crab
- **WHEN** they hit it with a machete
- **THEN** the whoosh is heard as the arm crosses and the crab's hurt after it, as the blow lands, once each

#### Scenario: Solo, a trap
- **GIVEN** one offline player with nobody swinging anything
- **WHEN** a creature is hurt
- **THEN** its hurt is heard at once

### Requirement: Whatever is seen to bite is heard to
As a creature's claws, jaws or teeth are seen to shut, on somebody or on the air, its `bite_sound_id` SHALL be heard from where it is. A creature whose state already says so at that instant names none. No creature drawn biting SHALL be without either.

#### Scenario: Solo, a pinch from the east
- **GIVEN** one offline player with a crab to the east
- **WHEN** its claw shuts
- **THEN** `crab_pinch` is heard once, from the east

### Requirement: Animals are heard to land, dive, brake and fall
Each peer SHALL play, as each is drawn and from where: `wings_up` as a bird leaves the ground and `wings_down` as it touches it, `bird_splash` as a dive ends in water and nothing as it ends on dry ground, `skid` as the run of an animal big enough to be heard braking ends (its own `skid_sound_id`: a dog, an iguana, a hutía), and `body_fall` as a dead animal comes down on the ground (`drop_plop` in the water). The beach's small birds and crabs SHALL be heard as they come back to their spot (`wings_down`) or dig themselves into the sand (`sand_dig`). A state a hit puts an animal in SHALL be heard with the blow too, never before it.

#### Scenario: Solo, a dive on the sand
- **GIVEN** one offline player with a gull over dry ground
- **WHEN** its dive ends
- **THEN** no splash is heard, and over water one is

### Requirement: The line, the bench, the weed and the wreck are heard as they are drawn
Each peer SHALL play `float_dip` as a float goes under at a nibble or a bite and `float_plop` as the line leaves the water; `bench_tap` and `bench_rasp` by turns while something is made at a bench, which the work radio answers to as to other work; `weed_off` as the last tuft of a mat of sargassum comes loose of a hull that is afloat; and `wreck_under` as the water closes over a vessel that came apart.

#### Scenario: Solo, a nibble
- **GIVEN** one offline player fishing from the shore
- **WHEN** the float dips, and later the line comes back
- **THEN** `float_dip` and `float_plop` are heard, each at its moment

### Requirement: The gust heard is the gust seen
While a storm blows, `gust` SHALL be heard as a gust is drawn crossing the screen, no two nearer than the first number of `gust_drawn_s`. With none drawn for the second number of `gust_drawn_s`, the storm's gusts SHALL come by the audio's own dice.

#### Scenario: Solo, the flashes turned down
- **GIVEN** one offline player who turned the flashes down, so no gust is drawn
- **WHEN** a squall blows
- **THEN** gusts are heard with gaps between them

### Requirement: A struck sound strikes at once
The sounds that answer to something seen to strike, shut or land, those the audio tools' tests name in `STRUCK`, SHALL reach half of their loudest within 60 ms of their start, and those tests SHALL measure it. A new one SHALL be added to that list.

#### Scenario: The crocodile's clap
- **GIVEN** the recipe of `croc_snap`
- **WHEN** it is rendered
- **THEN** the clap comes within 60 ms
