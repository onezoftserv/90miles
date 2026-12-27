## MODIFIED Requirements

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), their own energy as the HUD's bar with its number, a green arrow beside it while the rest still gives more, and "Cualquier tecla o botón pa' levantarte", with a picture of who sleeps over the lines ("Who sleeps is seen") and three small "z" rising and fading from this player's head in it. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press asks the host to get the player up. The cover, the "z", the short lines and the bar's pulse keep the player's own time however fast the night runs. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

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
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…", their energy and "Cualquier tecla o botón pa' levantarte"; when they get up the lines go and the cover clears
