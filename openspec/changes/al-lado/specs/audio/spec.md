## ADDED Requirements

### Requirement: A friend's blow and meal are heard
- When another player's health falls at once by what the bars count as a hit (`HurtCueTuning.change_margin` past the steady loss), each peer near SHALL hear `mate_hurt` once from that player, `blow_wait_s` (under a tenth of a second) after it is read and without waiting for a stroke to be drawn. From `big_hit` on it SHALL be louder and lower.
- It SHALL NOT be heard for the body the HUD shows (one's own, or the watched friend's for a dead player), for one who is down, dead, taken or gone, for the blow that puts them down, nor when a blow to the body the HUD shows was read no more than `one_blow_s` before it or is read before it is told.
- When another player is better at once and, within `meal_within_s`, their own bag or that of a player in reach has lost something eaten, drunk or applied, each peer near SHALL hear that use's own sound (`HandSoundTuning.use_ids`) once from them, `mate_db` softer than one's own. Food that also hurts SHALL be heard as the meal alone.
- Whoever feeds or bandages a friend SHALL NOT hear it a second time from the friend. A thing moved between pockets, handed over, thrown or set down SHALL NOT be heard as a meal by itself, and one handed or thrown to a friend SHALL NOT be heard as what that friend has just had, whichever comes first, the word of it or the bags.
- A friend's meal SHALL NOT take the place of the listener's own: the gap of the sound SHALL be counted apart for the two.
- What happens in the first `settle_s` after a player is first seen SHALL make none of these sounds. They write nothing to the session and add no synced property or RPC.

#### Scenario: Solo, nobody beside you
- **GIVEN** one offline player who is hungry
- **WHEN** they eat and are then hit
- **THEN** neither `mate_hurt` nor any sound of a friend's meal is heard

#### Scenario: Bitten behind your back
- **GIVEN** two players, one a few tiles to the right of the other
- **WHEN** the one on the right loses 10 health at once
- **THEN** the other hears `mate_hurt` once, from the right

#### Scenario: A friend feeds a friend
- **GIVEN** three players side by side, one of them with burnt skin
- **WHEN** the second puts aloe on them
- **THEN** the third hears `bandage` once, from the one who was burnt

#### Scenario: One blow for two, on a guest
- **GIVEN** a host and a guest
- **WHEN** one blow takes both, and the guest reads the host's health a moment before their own
- **THEN** the guest does not hear `mate_hurt`

#### Scenario: Handed to somebody who drinks
- **GIVEN** three players side by side
- **WHEN** the second hands food to the third, who gets better by something else in that instant
- **THEN** the first hears `hand_over` and not `munch`

#### Scenario: Down
- **GIVEN** two players
- **WHEN** a blow puts one of them down
- **THEN** the other hears `mate_down` and not `mate_hurt`

### Requirement: A friend's catch is heard
- When something fished flies to another player's hands and arrives, each peer near SHALL hear `fish_landed` from them, `mate_db` softer than one's own and never in its place, if the last hold they finished was a fishing one and that was no more than `landed_within_s` before.
- A cup filled with seawater SHALL NOT be heard as a catch, not even right after a cast that brought up nothing. One's own catch SHALL be heard once, as before.

#### Scenario: Solo, one's own fish
- **GIVEN** one offline player who casts the net and catches a fish
- **WHEN** it reaches their hands
- **THEN** `fish_landed` is heard once

#### Scenario: A cup of sea
- **GIVEN** two players, one of whom fills a cup from the sea
- **WHEN** it flies to their hands
- **THEN** the other hears `sea_scoop` and not `fish_landed`

### Requirement: Getting up and being dragged are heard
- When a player who rested (a siesta, a night, a bed, a wait) is awake again, `get_up` SHALL be heard from them once, `get_up_after_s` later, a teammate's softer and never in the place of one's own. Not from the dominoes table, not for one who by then is down, dead, given up, captive, taken, gone or resting again, and not when a blow took some of their health in the `struck_within_s` before they stopped resting or since.
- While a body is dragged by the arms over ground, `body_drag` SHALL be heard from it as the pull starts and then every `haul_step_px`. A move farther than `drag_jump_px` in a frame, a captive led by a soldier, a body in the water and one on a deck SHALL make no such sound.

#### Scenario: Solo, up from a siesta
- **GIVEN** one offline player at their siesta
- **WHEN** they get up
- **THEN** `get_up` is heard once

#### Scenario: Beaten out of sleep, on a guest
- **GIVEN** a host asleep and a guest beside them
- **WHEN** the host's player is hit, and the guest is told that they are up before their health is
- **THEN** the guest hears `mate_hurt` and not `get_up`

#### Scenario: Everybody up at dawn
- **GIVEN** a guest and the host, both asleep
- **WHEN** both are awake in the same instant
- **THEN** the guest hears `get_up` for themselves, and a softer one for the host

#### Scenario: Pulled out of the sun
- **GIVEN** three players, one of them down
- **WHEN** a second drags them 6 tiles over the sand
- **THEN** the third hears `body_drag` 4 to 6 times, and then no more

### Requirement: A lost signal is heard
- When a teammate goes silent or is given up as disconnected, every other peer SHALL hear `signal_gone` once, however far away they are, from their side. Both, one after the other, SHALL be one loss.
- A silence that begins while the whole party rests, or within `PlayerNet.SILENCE_S` after, SHALL be heard only once it has lasted `PlayerNet.SILENCE_S` of the listener's own seconds, for the host counts it on a clock that runs faster then. One that ends before SHALL make neither sound. One who is given up SHALL be heard at once.
- When that teammate is heard again, or takes their kept place again, `signal_back` SHALL be heard once. When they are taken out of the run instead, nothing SHALL be heard.
- A guest whose host goes silent SHALL hear the same two for the host. Both sounds SHALL have a caption.
- A teammate who was away already when a peer joined SHALL NOT be heard to go.

#### Scenario: Solo, no line to lose
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Gone and back
- **GIVEN** two players
- **WHEN** one goes silent, is given up, and joins again within the time their place is kept
- **THEN** the other hears `signal_gone` once and then `signal_back` once

#### Scenario: A night slept fast
- **GIVEN** a party asleep, the night six times as fast, and a dead friend whose line is fine
- **WHEN** one of their signs of life is lost on the way now and then
- **THEN** neither sound is heard

#### Scenario: The host goes silent
- **GIVEN** a guest
- **WHEN** nothing comes from the host for a while, and then it does
- **THEN** the guest hears `signal_gone` once and then `signal_back` once

### Requirement: The dead who help are heard
- When a dead teammate points at a spot, each peer near it SHALL hear `anima_point` from the mark, and when they nudge a thing, `anima_nudge` from where it came to rest. Both SHALL be softer than the cue of their warning, which stays as it was.

#### Scenario: Solo, no dead to help
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** neither sound is heard

#### Scenario: A point on the right
- **GIVEN** two players, one of them dead
- **WHEN** the dead one points at a spot to the right of the other
- **THEN** `anima_point` is heard once, from the right

### Requirement: Pulling free is heard
- While something grips a peer's own player, each fresh press of interact SHALL be heard as `grip_tug`, no more often than the sound's own gap. A key held down is one press. The gap SHALL be shorter than the pulses of a held key, so each of those is heard.
- Another player's presses SHALL NOT be heard, for only the host knows of them.

#### Scenario: Solo, in its jaws
- **GIVEN** one offline player held by a creature
- **WHEN** they press interact three times
- **THEN** `grip_tug` is heard three times, and not once they are free
