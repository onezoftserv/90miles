## ADDED Requirements

### Requirement: A screen answers
- A screen SHALL be able to say one of nine things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address; a port that opens `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`.
- While a direction is held the highlight SHALL tick no more often than `move_gap_s`, in a list that drops down too. A direction held since before a menu came up, with the player walking, SHALL not tick. Enter in a text field, a letter written with the gamepad and a thing sent to be made SHALL be heard as presses, a look tried on as `ui_toggle`, and the list of things to make as a window that opens and shuts.

#### Scenario: Solo, a key the game keeps
- **GIVEN** one player in "Cambiar teclas" with a row waiting for its key
- **WHEN** they press one the game keeps, and then a good one
- **THEN** `refuse` and then `ui_toggle` are heard, and nothing else

#### Scenario: Nobody at the other end
- **GIVEN** a player who pressed "Conectar" and looked away
- **WHEN** the join fails
- **THEN** `no_answer` is heard once

### Requirement: The run that stops says so
- A guest whose host is lost in a run SHALL hear `line_dropped`, or `run_kept` when the host kept the run for another day, and the title's tune SHALL come up under the window that says so. On the summary a lost host SHALL be `seat_out`.
- "Guardar y salir" SHALL be heard as `run_kept` when the run is kept and as refused when it is not. The saves made while playing SHALL make no sound.

#### Scenario: Solo, tomorrow I go on
- **GIVEN** one offline player ashore
- **WHEN** they leave the run for later
- **THEN** `run_kept` is heard once as the title comes, and no `ui_back`

### Requirement: Papers are heard as they are seen
- A sign or a found page SHALL be `page_turn` as it opens or is turned, and `note_shut` as it is put down.
- Each line written on the landing card after its first SHALL be `pencil_line`, and the scene that gives way to the libreta `page_turn`.
- The storyteller's card SHALL be `card_in`, `card_wait_s` after it comes up, unless a sound that has a caption or is listed in `card_spoken_for` was heard, or a loop that has one came up, since `card_news_s` before it. While another window lies over the card it SHALL wait, and a card that has gone SHALL say nothing.

#### Scenario: Solo, the generator coughs
- **GIVEN** one offline player who starts a generator, which is heard
- **WHEN** the storyteller's card tells of it
- **THEN** `card_in` is not heard

### Requirement: The lobby says who sits down
- A guest SHALL hear `seat_in` once as their lobby first lists who is aboard. The host's call to another trip SHALL be `guamo` in its place.
- When somebody else aboard changes their look and leaves it so for `look_after_s`, one syllable of that seat's instrument SHALL be heard, for each who does.

#### Scenario: Forty shirts
- **GIVEN** a lobby with a friend in it
- **WHEN** they go through three shirts in two seconds and stay with the last
- **THEN** one syllable of theirs is heard, after the last

### Requirement: A volume is heard by what it turns
- In "Sonido", a step of the ambience SHALL play `sample_ambience`, one of the voices a syllable of the player's own instrument, and one of the music `sample_music` while the run is paused, each at the volume just set. The rest SHALL be heard by the button's own press.

#### Scenario: Solo, paused
- **GIVEN** one offline player with the run paused
- **WHEN** they turn the music down a step
- **THEN** `sample_music` is heard at the new volume
