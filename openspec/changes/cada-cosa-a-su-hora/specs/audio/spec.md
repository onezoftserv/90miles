## ADDED Requirements

### Requirement: A run's end is told in order
- What a run's summary has to say SHALL be heard one thing after another: the bells of the last death while they still ring, the cheer of a record, each prize with its row, a higher level, and the tune of a lost run (`lost_tune`) last.
- Nothing of it SHALL come out while the fade of the run's end, a scene, a page or a window is over the summary, nor in the first half second after a page or a window is closed (`PRIZE_FIRST_S`), when its button is heard.
- The first of it SHALL come no sooner than `BELLS_S` after the last death of the run, however the run ended, also with "Reducir destellos", which only makes the prizes come together. A run that ended longer after its last death SHALL NOT wait for bells. The tune of a landing or of a party that stayed SHALL wait for those bells too, and come at once when none ring.
- The tune of a lost run SHALL be heard once, `lost_after_s` after the last thing told (the cheer is one of them), `lost_after_big_s` after a big prize, or as the bells end when there was nothing to tell. A run with a scene before its summary SHALL have it over the scene in its place, or last of all when the scene was left before it came.
- It SHALL NOT be heard by whoever lived to see a landing, by a party that stayed, by whoever was alive when a dropped line cut their run short or when they left it or gave it up, nor by whoever opened a page or a window over the summary before it came. A player who had died before their party landed SHALL hear it.
- A press that brings out at once all that was still to come, a phone's back too, SHALL be heard as one prize, the big one when there is one among them, and nothing else. It, the level and the tune SHALL still wait for the bells and the cheer.
- Each peer SHALL hear the end of its own run, from its own summary. These sounds write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and are the same solo and offline.

#### Scenario: Solo, two prizes and a level
- **GIVEN** one offline player whose death ends a run that won two small prizes and a level
- **WHEN** the summary comes up
- **THEN** `died` rings alone, `prize` is first heard once the bells have ended (2.4 s) and the picture is clear, never sooner, and then with each row, once more and higher for the level, and then `lost_tune`, and nothing of it twice

#### Scenario: Solo, nothing won
- **GIVEN** one offline player whose death ends a run that won nothing
- **WHEN** the summary comes up
- **THEN** `lost_tune` is heard once the bells have ended (2.4 s) and the picture is clear, and nothing else is

#### Scenario: A friend had landed
- **GIVEN** two players on the last island of the journey, one of whom has crossed and waits on the far shore
- **WHEN** the other dies, which ends the run
- **THEN** whoever died hears nothing over the bells, and then what they won and `lost_tune`, and the one who landed hears `landing_tune` as the bells end

#### Scenario: Solo, a scene left early
- **GIVEN** one offline player sent back by a cutter, who has read that scene before
- **WHEN** they leave it with Esc before its tune came
- **THEN** the prizes and the level are heard, and `lost_tune` once, after them

#### Scenario: The host is gone
- **GIVEN** a guest whose player is alive
- **WHEN** the host's line drops for good and the summary comes up
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a page over the summary
- **GIVEN** one offline player who opens "Recuerdos", "Tu oficio" or "Tu pinta" over the summary before all of it is told
- **WHEN** they stay there for a while and close it
- **THEN** nothing of the run is heard meanwhile, the prizes still to come and the level are heard from half a second after they close it, and `lost_tune` is not

#### Scenario: Solo, a run given up
- **GIVEN** one offline player on their feet who gives the run up from its menu, once it counts
- **WHEN** its summary has told what it was worth
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a press for all of it
- **GIVEN** one offline player whose lost run won four small prizes, one of them out
- **WHEN** they press to see the rest
- **THEN** `prize` is heard once for the other three, then once for the level, and then `lost_tune`

### Requirement: A record is cheered when it is seen
The raft on the summary's strip SHALL set out once the picture is clear. While the bells of a death ring it SHALL get to its mile no sooner than they end; a run too far for that SHALL sail on past them at its usual speed. With "Reducir destellos" the raft is there at once, and its cheer waits all the same. A run that got further than the best one before it, or landed sooner than any before it, SHALL be cheered once (`morale_up`), as the raft is there and never over the bells, and its first prize SHALL come `AFTER_CHEER_S` later. The raft's way there makes no sound, and neither does a run that is no record.

#### Scenario: Solo, further than ever
- **GIVEN** one offline player who dies further out than any run before
- **WHEN** the summary comes up
- **THEN** `morale_up` is heard as the raft gets there, no sooner than the bells end (2.4 s), and the first `prize` `AFTER_CHEER_S` after it

### Requirement: Whoever sits down in a rematch is heard then
- When the host calls everybody to another trip, the host SHALL hear `seat_in` for a friend who still reads their summary as they come to stand in the lobby, and not as their name comes. For whoever reads nothing it SHALL be `seat_after_s` after their name came. Whoever goes from the lobby to read SHALL make no sound while their name is there. `seat_out` SHALL be heard only for whoever had sat down, and not for a friend who goes home from their summary.
- A guest who goes to the boat from their summary SHALL hear `seat_in` in place of the button's press. On a guest's screen everybody listed stands there, and is heard as in any lobby.
- A syllable SHALL be heard only for a change from one look to another, and not for whoever comes, goes or moves up a place.

#### Scenario: A friend still reads
- **GIVEN** a host and a guest over a network whose run has ended
- **WHEN** the host calls another trip and the guest presses "Al bote" three seconds later
- **THEN** the guest alone hears `guamo` at the call, both hear `seat_in` at the press, and nobody hears a syllable

#### Scenario: A friend goes home from their summary
- **GIVEN** a host in the lobby of another trip whose friend still reads how it went
- **WHEN** the friend goes back to the title
- **THEN** the host hears neither `seat_in` nor `seat_out`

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

### Requirement: A screen answers
- A screen SHALL be able to say one of ten things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back, aboard) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a raft's name that cannot be paid for, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address; a port that opens `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`. Aboard SHALL be said by a guest who goes to the boat from their summary, and is `seat_in`.
- While a direction is held the highlight SHALL tick no more often than `move_gap_s`, in a list that drops down too. A direction held since before a menu came up, with the player walking, SHALL not tick. Enter in a text field, a letter written with the gamepad and a thing sent to be made SHALL be heard as presses, a look tried on as `ui_toggle`, and the list of things to make as a window that opens and shuts.

#### Scenario: Solo, a key the game keeps
- **GIVEN** one player in "Cambiar teclas" with a row waiting for its key
- **WHEN** they press one the game keeps, and then a good one
- **THEN** `refuse` and then `ui_toggle` are heard, and nothing else

#### Scenario: Nobody at the other end
- **GIVEN** a player who pressed "Conectar" and looked away
- **WHEN** the join fails
- **THEN** `no_answer` is heard once

### Requirement: The lobby says who sits down
- A guest SHALL hear `seat_in` once as their lobby first lists who is aboard. In a rematch the host's call SHALL be `guamo`, heard by whoever is called and not by the host, and the guest's own `seat_in` SHALL come later, as they go to the boat ("Whoever sits down in a rematch is heard then"); the list that is filled in then SHALL make no sound.
- When somebody else aboard changes their look and leaves it so for `look_after_s`, one syllable of that seat's instrument SHALL be heard, for each who does.

#### Scenario: Forty shirts
- **GIVEN** a lobby with a friend in it
- **WHEN** they go through three shirts in two seconds and stay with the last
- **THEN** one syllable of theirs is heard, after the last

### Requirement: Menus are heard
- One listener under the shell SHALL give every button, switch, picker, slider, hold panel, map and libreta page its sound as it enters the tree, without the screen naming one: `ui_move` as the highlight moves within `move_within_s` of a key, a stick or the mouse; `ui_press`, `ui_toggle`, `ui_slide` and `ui_back` for what is pressed; `choice_open` for a window of choices on the HUD; `map_open`, `map_close` and `page_turn` for paper. Buttons that differ SHALL be listed by node name in `game/resources/menu_sounds.tres`.
- Of what is asked for in one frame only the sound that says most SHALL play, and none in a frame where the screen played one of `spoken_for`. The map SHALL be heard to fold in the frame that hides it, so that the button or the key that folds it is not heard as well, and a run that ends with the map open folds nothing.
- The lobby SHALL sound `seat_in` as a player sits down in it ("Whoever sits down in a rematch is heard then") and `seat_out` as one who sat there leaves, and every peer SHALL hear `begin_trip` as its run begins.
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
