## ADDED Requirements

### Requirement: Every creature is drawn from frames
Every shipped creature that is not a weather or crossing boss proxy, a patrol boat or a shore soldier SHALL be drawn from its own sprite frames by its look, with an art entry of its own: the hutía, the stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas included. A creature whose file has only a `drawn_shape` is still drawn from that shape by the mood until it has frames. Water creatures are cut at the water line with no shadow; land creatures stand on a drop shadow. The same holds with exactly 1 player, offline.

#### Scenario: A solo player on a beach with the hutía, the dogs and the colony
- **GIVEN** a single offline player and a hutía, a stray dog, a gull colony and a tied dog on a beach
- **WHEN** they are drawn
- **THEN** each plays `idle` from its own frames and the mood draws no shape for any of them

#### Scenario: The water creatures' states
- **GIVEN** a moray and a man o' war in the shallows
- **WHEN** the moray hides, rises and sinks, and the man o' war rests after a sting
- **THEN** they play `hidden`, `rise`, `sink` and `rest`, cut at the water line, with no shadow

#### Scenario: A creature with only a shape
- **GIVEN** a creature file with a `drawn_shape` and no frames
- **WHEN** it is drawn
- **THEN** its look shows nothing and the mood draws its shape

### Requirement: Sleep and stir drawn from frames
A sleeping creature SHALL play `sleep`, and a creature without a brain SHALL play its stir step (`rustle`, `alert`, `swarm`), each when its frames have that animation; sleep wins over the stir step, and a creature with a brain plays its state whatever its stir. The mood's marks still draw over the sprite. Every peer draws it from the synced values; a solo player sees the same.

#### Scenario: A sleeping hutía and a stirred colony
- **GIVEN** a hutía and a gull colony on a beach
- **WHEN** the hutía falls asleep and the colony's stir rises from calm to swarm
- **THEN** the hutía plays `sleep`, and the colony plays `idle`, `rustle`, `alert` and `swarm` in turn

#### Scenario: A hungry dog stirred
- **GIVEN** a stray dog in its hungry state whose stir stands at alert
- **WHEN** it is drawn
- **THEN** it plays `hungry`

### Requirement: El Tigre reads as the boss
El Tigre SHALL be drawn from frames of its own, not the reef shark's: larger than the reef shark's, with `idle`, `idle_up`, `idle_down`, `move_side`, `move_up`, `move_down` and a `strike` that plays once as it turns away, cut at the water line with no shadow.

#### Scenario: El Tigre against the reef shark
- **GIVEN** El Tigre and a reef shark
- **WHEN** their frames are compared
- **THEN** El Tigre's come from a different file, its idle frame is wider, and its art entry plays `strike` once on entering `retreat`
