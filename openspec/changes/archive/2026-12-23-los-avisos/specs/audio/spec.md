## ADDED Requirements

### Requirement: Menus are heard
- One listener under the shell SHALL give every button, switch, picker, slider, hold panel, map and libreta page its sound as it enters the tree, without the screen naming one: `ui_move` as the highlight moves within `move_within_s` of a key, a stick or the mouse; `ui_press`, `ui_toggle`, `ui_slide` and `ui_back` for what is pressed; `choice_open` for a window of choices on the HUD; `map_open`, `map_close` and `page_turn` for paper. Buttons that differ SHALL be listed by node name in `game/resources/menu_sounds.tres`.
- Of what is asked for in one frame only the sound that says most SHALL play, and none in a frame where the screen played one of `spoken_for`.
- The lobby SHALL sound `seat_in` as a player joins it and `seat_out` as one leaves, and every peer SHALL hear `begin_trip` as its run begins.
- These sounds SHALL play on voices that the solo pause does not freeze.

#### Scenario: Solo, one press
- **GIVEN** the title screen on an install with no network
- **WHEN** the player presses the button that opens the settings
- **THEN** `ui_press` is heard once, and `ui_back` as they go back

#### Scenario: A screen that opens is no move
- **WHEN** a screen opens with its first button lit and nobody pressed a direction
- **THEN** `ui_move` is not heard

### Requirement: Trouble is heard before it is read
- This peer SHALL hear its own player's hunger, health and energy fall to `low_at`, once each until that meter has been over `rearm_above`; the start of a sunstroke; the breath running out in the water; the start of the statuses listed in `alarm_sounds.tres` and the end of those it can cure; and a theft from their bag.
- Two of these warnings SHALL be at least `gap_s` apart, the worst first.
- Every peer SHALL hear a player fall, die and get up: its own at full level, a teammate's from their side and at no loss for distance. While its own player is on their last stand the loop `last_stand` SHALL be held, and stop as they are up or dead.
- Every peer SHALL hear `night_near` once as dusk begins.
- What was so when the run was joined or gone on with SHALL make no sound, a death or an arrest of the last sitting among it.
- The death that ends a run SHALL be heard too, solo and on the host. The tune of a lost run's summary SHALL wait until its bells have rung (`LOST_TUNE_AFTER_S`), never over them.

#### Scenario: Solo, hungry
- **GIVEN** one offline player
- **WHEN** their hunger falls to 24, rises to 30 and falls to 20
- **THEN** `hunger_low` is heard once

#### Scenario: Solo last stand
- **GIVEN** one offline player who goes down
- **WHEN** the last stand begins and they get up in time
- **THEN** `self_down` is heard, the loop beats while it lasts, and `back_up` is heard at its end

### Requirement: What goes right is heard
- This peer SHALL hear, once each as it happens: a skill level and a recipe of its own player, an animal new to its album, a way off learned, what the guards kept, a favour done, a companion who joins and one who dies, a feat of the party, and `boss_won` in place of `feat_done` for the feats listed in `boss_feats`. A page of the libreta SHALL sound only when no other news did in the last 0.8 s.
- A promise made and one kept SHALL have sounds of their own, and one kept SHALL be heard in place of `back_up`.

#### Scenario: Solo, El Tigre driven off
- **GIVEN** one offline player
- **WHEN** the party's feat `drive_off_el_tigre` is told
- **THEN** `boss_won` is heard once and `feat_done` is not

### Requirement: The raid gathers and goes home by ear
The night raid's warning SHALL play `raid_near` as the wave gathers and as it leaves the nest, and `raid_over` once no raider of it is left, for a player on that island.

#### Scenario: Solo, the last crab
- **GIVEN** one offline player on an island with a wave out of its nest
- **WHEN** the last raider is gone
- **THEN** `raid_over` is heard once

### Requirement: Prizes are counted out loud
As each prize comes out on a run's summary it SHALL be heard once with its row: `prize`, each a little higher than the last, or `prize_big` for an ending read for the first time and for a new oficio. Prizes that come out together SHALL be heard `prize_gap_s` apart. After the last, `prize_big` SHALL be heard for a higher Experiencia level. A run that won nothing SHALL add no sound.

#### Scenario: Solo, three prizes and a level
- **GIVEN** the summary of a solo run that won a keepsake, two looks and a level
- **WHEN** it is on the screen
- **THEN** `prize` is heard three times and `prize_big` once

### Requirement: A warning is not cut by a conversation
The audio service SHALL hold 16 one-shots at once and take a voice that has finished before one still being heard.

#### Scenario: Solo, one sound too many
- **GIVEN** one offline player with every voice in use, one of which has finished
- **WHEN** another sound is asked for
- **THEN** it plays on the voice that had finished, and those still being heard go on

### Requirement: The alarms never change the simulation
The sounds of this change SHALL write nothing to the session or its bodies, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Only listening
- **GIVEN** a solo player, offline, with an alarm about to sound
- **WHEN** it is heard
- **THEN** the session, the bodies and the state of the game's dice are what they were
