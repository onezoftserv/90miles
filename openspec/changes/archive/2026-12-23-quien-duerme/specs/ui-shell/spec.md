## ADDED Requirements

### Requirement: Who sleeps is seen
While this peer's own player rests with their eyes closed, a picture SHALL stand over the lines of "Eyes closed": every member of the party who rests, this player first, sat asleep in their own look and pinta at twice the size they have on the island. By the picture's people SHALL stand the fire when this player sleeps by one, a palm in a siesta or a wait for the dark in the shade, or the family's bed with its net down, which holds its sleepers, for whoever lies in it. Under them SHALL run the day's strip of the clock, its marker at the hour now. The "z" SHALL rise from this player's head. The fire, the breath and the "z" SHALL keep their own pace however fast the rest makes the world run. Nothing of the island outside SHALL be told by it. Somebody who lies down or gets up SHALL come into it or leave it at once. One offline player sees themselves.

#### Scenario: One player by their fire
- **GIVEN** one offline player who lies down at night by a lit fire
- **WHEN** their eyes are closed
- **THEN** they see their own figure asleep beside a burning fire, and the strip's marker goes along the night

#### Scenario: A friend lies down too
- **GIVEN** three players, one of them asleep by a fire
- **WHEN** a second one lies down
- **THEN** the sleeper sees both, one on each side of the fire, and "2 de 3 durmiendo. Falta" with the third one's name

### Requirement: The lines of the dominoes table stand in a window
While this peer's own player sits at the dominoes table, what they do, the count and how to get up SHALL stand in one window as wide as its words, under the objective's row and off the middle of the screen, and under any window of the HUD that already stands there (a friend's note, a boss's bar). A short line shown meanwhile SHALL stand under that window.

#### Scenario: Sitting down to play
- **GIVEN** two players at the table
- **WHEN** the game starts
- **THEN** both see themselves and the table with no words over them, and the three lines in the window above

#### Scenario: One player offline with a companion
- **GIVEN** a run with exactly 1 player and a companion near the table
- **WHEN** they sit down to play
- **THEN** the window says what they do and how to get up, with no count

#### Scenario: One player offline with nobody near
- **GIVEN** a run with exactly 1 player and no companion near the table
- **WHEN** they ask to play
- **THEN** no window opens, and the line says it takes somebody to play with

## MODIFIED Requirements

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), their own energy as the HUD's bar with its number, a green arrow beside it while the rest still gives more, and "Cualquier tecla pa' levantarte", with a picture of who sleeps over the lines ("Who sleeps is seen") and three small "z" rising and fading from this player's head in it. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press asks the host to get the player up. The cover, the "z", the short lines and the bar's pulse keep the player's own time however fast the night runs. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: Solo watches their energy come back
- **GIVEN** one offline player with energy 20 asleep by a fire
- **WHEN** 60 s of the night pass
- **THEN** the bar over their closed eyes has gone from 20 to 62; when they get up it goes and the HUD's own bar reads the same

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…", their energy and "Cualquier tecla pa' levantarte"; when they get up the lines go and the cover clears
