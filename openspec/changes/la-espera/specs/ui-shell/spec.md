## MODIFIED Requirements

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu the peer reads what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), and "Cualquier tecla pa' levantarte". Any key, button or mouse press asks the host to get the player up. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" with the button's label for the device in use; within `wait_hint_tiles` (6) of a ready raft that waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] a la sombra"; otherwise no hint. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta", nothing, "[R] Acostarte a dormir", nothing
