## MODIFIED Requirements

### Requirement: Settings
The settings screen SHALL hold the player name, fullscreen, the scale (automatic or 1× to 4×), the pixel filter, "Reducir destellos" (reduce flashes, off by default) and "Volumen" (0 to 100 % in steps of 10, default 80 %; audio "Volume level"), and keep them per install across launches. A volume change is heard at once. Esc and the gamepad back button return to the previous screen from every menu screen; in the host's lobby, which closes for everyone, they do what its leave button does, with its question while anyone else is aboard. The screen SHALL open with the language chosen, never with the name being typed. Pressing or dragging along the volume's bar, here and in the sound window, SHALL pick that level.

#### Scenario: Name kept
- **GIVEN** a player who sets the name "Dayana" and closes the game
- **WHEN** the game starts again
- **THEN** the name is "Dayana" and it is the name the lobby shows

#### Scenario: Esc in the host's lobby
- **GIVEN** a host in the lobby with a joined player
- **WHEN** the host presses Esc
- **THEN** they are asked whether to close it, and the lobby stays while they have not said yes; a client pressing Esc in its lobby leaves it, and so does a host with nobody aboard

#### Scenario: Reduce flashes kept
- **GIVEN** a player who ticks "Reducir destellos" and closes the game
- **WHEN** the game starts again
- **THEN** the box is still ticked and hits and uses show without flashes

#### Scenario: Volume kept
- **GIVEN** a solo player, offline, on a fresh install, whose "Volumen" reads 80 %
- **WHEN** they step it down three times to 50 % and close the game
- **THEN** the game starts again at 50 %, and the level was applied to the sound as each step was taken

#### Scenario: The volume by its bar, solo
- **GIVEN** a solo player whose volume reads 80 %
- **WHEN** they click the bar's third cell
- **THEN** it reads 30 % and is heard at once

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by the energy they give now, "(+60 de energía)", when there is any to gain: survival-meters "What a night's sleep pays is said") with the button's label for the device in use; within `wait_hint_tiles` (6) of a ready raft that waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, the island's raft is not built and no threat is known; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (+28 de energía)", nothing, "[R] Acostarte a dormir (+60 de energía)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: la noche vuela", then nothing for the rest of that night
