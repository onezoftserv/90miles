## ADDED Requirements

### Requirement: A run's end is told in order
- What a run's summary has to say SHALL be heard one thing after another: the bells of the death that ended the run, the cheer of a record, each prize with its row, a higher level, and the tune of a lost run (`lost_tune`) last.
- Nothing of it SHALL come out while the fade of the run's end, a scene, a page or a window is over the summary. After a death that ended the run the first of it SHALL come no sooner than `BELLS_S`, also with "Reducir destellos", which only makes the prizes come together. A run that ended with a landing, a stay or a dropped line SHALL NOT wait for bells.
- The tune SHALL be heard once, `lost_after_s` after the last thing told, `lost_after_big_s` after a big prize, or as the bells end when there was nothing to tell. A run with a scene before its summary SHALL have it over the scene in its place. It SHALL NOT be heard for a run that landed or stayed, nor for one cut by a dropped line when the listener's own player was alive.
- A press that brings out at once all that was still to come SHALL be heard as one prize, the big one when there is one among them, and the level and the tune SHALL still wait for the bells and the cheer.
- Each peer SHALL hear the end of its own run, from its own summary. These sounds write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and are the same solo and offline.

#### Scenario: Solo, two prizes and a level
- **GIVEN** one offline player whose death ends a run that won two small prizes and a level
- **WHEN** the summary comes up
- **THEN** `died` rings alone, `prize` is first heard at 2.4 s and then with each row, once more and higher for the level, and then `lost_tune`, and nothing of it twice

#### Scenario: Solo, nothing won
- **GIVEN** one offline player whose death ends a run that won nothing
- **WHEN** the summary comes up
- **THEN** `lost_tune` answers the bells at 2.4 s, and nothing else is heard

#### Scenario: The host is gone
- **GIVEN** a guest whose player is alive
- **WHEN** the host's line drops for good and the summary comes up
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a page over the summary
- **GIVEN** one offline player who opens a page over the summary before the prizes are out
- **WHEN** they read it for a while and close it
- **THEN** the rest of the prizes and the tune are heard after they close it

#### Scenario: Solo, a press for all of it
- **GIVEN** one offline player whose lost run won four small prizes, one of them out
- **WHEN** they press to see the rest
- **THEN** `prize` is heard once for the other three, then once for the level, and then `lost_tune`

### Requirement: A record is cheered when it is seen
The raft on the summary's strip SHALL set out once the picture is clear. While the bells of a death ring it SHALL take as long as they do to get to its mile. A run that got further than the best one before it, or landed sooner than any before it, SHALL be cheered once (`morale_up`), as the raft is there and never over the bells, and its first prize SHALL come `AFTER_CHEER_S` later. The raft's way there makes no sound, and neither does a run that is no record.

#### Scenario: Solo, further than ever
- **GIVEN** one offline player who dies further out than any run before
- **WHEN** the summary comes up
- **THEN** `morale_up` is heard at 2.4 s as the raft gets there, and the first `prize` at 3 s

### Requirement: Whoever sits down in a rematch is heard then
- When the host calls everybody to another trip, the host SHALL hear `seat_in` for a friend who still reads their summary as they come to stand in the lobby, and not as their name comes. For whoever reads nothing it SHALL be `seat_after_s` after their name came. Whoever goes from the lobby to read SHALL make no sound while their name is there.
- A guest who goes to the boat from their summary SHALL hear `seat_in` in place of the button's press. On a guest's screen everybody listed stands there, and is heard as in any lobby.
- A syllable SHALL be heard only for a change from one look to another, and not for whoever comes, goes or moves up a place.

#### Scenario: A friend still reads
- **GIVEN** a host and a guest over a network whose run has ended
- **WHEN** the host calls another trip and the guest presses "Al bote" three seconds later
- **THEN** both hear `guamo` at the call and `seat_in` at the press, and no syllable

#### Scenario: Solo, nobody sits down
- **GIVEN** one offline player in the lobby of another trip
- **WHEN** they wait there
- **THEN** neither `seat_in` nor a syllable is heard

### Requirement: A raft's name that cannot be paid is refused
A press on a name for the raft that the player cannot pay for SHALL be heard as `refuse` and not as a button, except on a phone, where a tap is how the row is read.

#### Scenario: Solo, too few recuerdos
- **GIVEN** one offline player with fewer recuerdos than a name costs
- **WHEN** they press its row
- **THEN** `refuse` is heard, `ui_press` is not, and nothing is taken from them

## MODIFIED Requirements

### Requirement: Menus are heard
- One listener under the shell SHALL give every button, switch, picker, slider, hold panel, map and libreta page its sound as it enters the tree, without the screen naming one: `ui_move` as the highlight moves within `move_within_s` of a key, a stick or the mouse; `ui_press`, `ui_toggle`, `ui_slide` and `ui_back` for what is pressed; `choice_open` for a window of choices on the HUD; `map_open`, `map_close` and `page_turn` for paper. Buttons that differ SHALL be listed by node name in `game/resources/menu_sounds.tres`.
- Of what is asked for in one frame only the sound that says most SHALL play, and none in a frame where the screen played one of `spoken_for`. The map SHALL be heard to fold in the frame that hides it, so that the button or the key that folds it is not heard as well, and a run that ends with the map open folds nothing.
- The lobby SHALL sound `seat_in` as a player sits down in it ("Whoever sits down in a rematch is heard then") and `seat_out` as one leaves, and every peer SHALL hear `begin_trip` as its run begins.
- These sounds SHALL play on voices that the solo pause does not freeze.

#### Scenario: Solo, one press
- **GIVEN** the title screen on an install with no network
- **WHEN** the player presses the button that opens the settings
- **THEN** `ui_press` is heard once, and `ui_back` as they go back

#### Scenario: A screen that opens is no move
- **WHEN** a screen opens with its first button lit and nobody pressed a direction
- **THEN** `ui_move` is not heard

#### Scenario: Solo, the map is folded
- **GIVEN** one offline player with the map open
- **WHEN** they close it with "Volver", with the map's key or with Esc
- **THEN** `map_close` is heard once, and `ui_back` is not

### Requirement: Trouble is heard before it is read
- This peer SHALL hear its own player's hunger, health and energy fall to `low_at`, once each until that meter has been over `rearm_above`; the start of a sunstroke; the breath running out in the water; the start of the statuses listed in `alarm_sounds.tres` and the end of those it can cure; and a theft from their bag.
- Two of these warnings SHALL be at least `gap_s` apart, the worst first.
- Every peer SHALL hear a player fall, die and get up: its own at full level, a teammate's from their side and at no loss for distance. While its own player is on their last stand the loop `last_stand` SHALL be held, and stop as they are up or dead.
- Every peer SHALL hear `night_near` once as dusk begins.
- What was so when the run was joined or gone on with SHALL make no sound, a death or an arrest of the last sitting among it.
- The death that ends a run SHALL be heard too, solo and on the host, and nothing of the summary SHALL be heard over its bells ("A run's end is told in order").

#### Scenario: Solo, hungry
- **GIVEN** one offline player
- **WHEN** their hunger falls to 24, rises to 30 and falls to 20
- **THEN** `hunger_low` is heard once

#### Scenario: Solo last stand
- **GIVEN** one offline player who goes down
- **WHEN** the last stand begins and they get up in time
- **THEN** `self_down` is heard, the loop beats while it lasts, and `back_up` is heard at its end

### Requirement: Prizes are counted out loud
As each prize comes out on a run's summary it SHALL be heard once with its row: `prize`, each a little higher than the last, or `prize_big` for an ending read for the first time, for a new oficio and for the last of a kind. Prizes that come out together SHALL be heard `prize_gap_s` apart. After the last, a higher Experiencia level SHALL be heard as one more `prize`, a step higher, and never as `prize_big`: only a lost run raises it. A run that won nothing SHALL add no prize.

#### Scenario: Solo, a level and nothing else
- **GIVEN** the summary of a solo run that won no prize and raised the level
- **WHEN** it has been on the screen for some seconds
- **THEN** `prize` is heard once and `prize_big` is not

### Requirement: Papers are heard as they are seen
- A sign or a found page SHALL be `page_turn` as it opens or is turned, and `note_shut` as it is put down.
- Each line written on the landing card after its first SHALL be `pencil_line`. A line that turns the leaf, and the scene that gives way to the libreta, SHALL be `page_turn` in its place. What is said over the picture of a scene is not written, and SHALL make no sound.
- The libreta SHALL be `note_shut` as it is done or left. A scene alone, or one left before the libreta opened, SHALL shut nothing.
- The storyteller's card SHALL be `card_in`, `card_wait_s` after it comes up, unless a sound that has a caption or is listed in `card_spoken_for` was heard, or a loop that has one came up, since `card_news_s` before it. While another window lies over the card it SHALL wait, and a card that has gone SHALL say nothing.

#### Scenario: Solo, the generator coughs
- **GIVEN** one offline player who starts a generator, which is heard
- **WHEN** the storyteller's card tells of it
- **THEN** `card_in` is not heard

#### Scenario: Solo, a landing read to its end
- **GIVEN** one offline player whose landing has a scene and then a libreta of more lines than two pages hold
- **WHEN** they read all of it
- **THEN** nothing is heard over the scene, `page_turn` as the libreta opens and as its leaf turns, `pencil_line` for the other lines, and `note_shut` at the end
