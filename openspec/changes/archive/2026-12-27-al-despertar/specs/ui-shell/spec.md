## ADDED Requirements

### Requirement: What a rest did is said on waking
When a player gets up from a rest with closed eyes (a night, a siesta, a wait, the family's bed), however it ended, each row of their meters window but Calor SHALL say beside it, for 9 s, by how many points it moved meanwhile, in the points the row shows: "+31" in the green of a rise, "-13" in cream. Ánimo that fell because the night was spent with no light and nobody near says so: "-12 a oscuras". The Ánimo row, which hides at rest, shows for as long as it has this to say. A meter that did not move says nothing, and after those seconds the rows go back to saying why they move ("Why a meter moves"). It is worked out on the peer that draws it from what that peer has synced. Whoever falls while asleep reads no bill. The dominoes table, whose eyes are open, has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, a night by the fire
- **GIVEN** one offline player with 45 health and 12 energy asleep by a fire from half past two
- **WHEN** dawn gets them up
- **THEN** beside the rows they read how much Salud and Energía rose and how much Sed and Hambre fell, and each number is the difference between what the row said when they lay down and what it says now

#### Scenario: Solo, a night in the dark
- **GIVEN** one offline player asleep under a roof with no fire near
- **WHEN** they get up with 8 Ánimo less
- **THEN** the Ánimo row says "-8 a oscuras"

#### Scenario: Solo, a little Ánimo lost
- **GIVEN** one offline player with 100 Ánimo who sleeps a while in the dark with the family's photo
- **WHEN** they get up with 95
- **THEN** the Ánimo row shows with "-5 a oscuras" beside it, and hides again after it

#### Scenario: A client's own bill
- **GIVEN** a host who stays up and a client who sleeps
- **WHEN** the client gets up
- **THEN** the client reads what its own meters did, and the host reads nothing

## MODIFIED Requirements

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), their own energy as the HUD's bar with its number and the arrow of what it really does ("Trend marks on the meters"), beside it their Salud the same way when they lay down hurt or are hurt meanwhile (its arrow falls while hunger, thirst or a poison takes more than the rest gives, and none shows while it stands still), and "Cualquier tecla o botón pa' levantarte", with a picture of who sleeps over the lines ("Who sleeps is seen") and three small "z" rising and fading from this player's head in it. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press asks the host to get the player up. The cover, the "z", the short lines and the bar's pulse keep the player's own time however fast the night runs. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: Solo watches their energy come back
- **GIVEN** one offline player with energy 20 asleep by a fire
- **WHEN** 60 s of the night pass
- **THEN** the bar over their closed eyes has gone from 20 to 62; when they get up it goes and the HUD's own bar reads the same

#### Scenario: Solo, hurt
- **GIVEN** one offline player with 60 health and 20 energy asleep by a fire
- **WHEN** the night goes by
- **THEN** two bars stand side by side over their closed eyes, both rising; whoever lay down whole sees only their energy

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…", their energy and "Cualquier tecla o botón pa' levantarte"; when they get up the lines go and the cover clears

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news, with what the state does and what lifts it ("Ánimo: Bajón. Enciende candela o busca compañía."; "Ánimo: Hundío. Te chupa la fuerza: candela, música o gente."); for forced visions, which the sun, a mushroom or the rum bring with Ánimo as high as it goes, it says what they do instead ("'Tás viendo visiones: no to' lo que ves 'tá ahí."); on a crossing, where neither fire nor music is at hand, it says the word alone; a mark that lifts says nothing, a language changed during the run is no other mark, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Ánimo" each time, and the mark is "Bajón", "Hundío" and none

#### Scenario: Solo mark on the notice row
- **GIVEN** one offline player's run HUD, the notice row empty
- **WHEN** morale drops to 40
- **THEN** the notice row reads "Ánimo: Bajón. Enciende candela o busca compañía." as news, and the Ánimo row still reads "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows reading "Ánimo", the notice row reads "'Tás viendo visiones: no to' lo que ves 'tá ahí.", and the window has gained that row and no other

#### Scenario: Solo, another language in low spirits
- **GIVEN** one offline player at morale 40 whose notice row said "Ánimo: Bajón"
- **WHEN** they pick English in the pause menu and close it
- **THEN** the mark is "Low" and the notice row says nothing of it again

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by what they give and take now, "(Energía +60)", when there is any: survival-meters "What a night's sleep pays is said"; the wait, for whoever has energy to gain, by "(y coges fuerza)") with the button's label for the device in use; within `wait_hint_tiles` (6) of what they leave on (the raft, or another way off that is ready: "The goal follows another way off") while it waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); at siesta time one with less than 25 energy who stands in the sun reads "Pa' una siesta, [R] bajo techo"; a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: descansas y la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, there is nothing ready to leave on (no raft built and no other way off ready), no threat is known and no friend is out on a crossing; with more than one living player on the island it reads "Fogatica y [R] to's: la noche vuela" ("Small fire, everyone [R]: the night flies"), since the night flies only when all of them lie down; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (Energía +28)", nothing, "[R] Acostarte a dormir (Energía +60)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: descansas y la noche vuela", then nothing for the rest of that night

#### Scenario: Two friends, told how the night goes by
- **GIVEN** a host and a client on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass
- **THEN** both read "Fogatica y [R] to's: la noche vuela"; with the friend out at sea instead, the one ashore reads nothing

#### Scenario: Solo, the skiff is ready and no raft is built
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near, no raft and the skiff mended
- **WHEN** 9 s pass
- **THEN** no night tip shows

#### Scenario: Solo, worn out at noon
- **GIVEN** one offline player with 20 energy in the sun at siesta time
- **WHEN** they stand there
- **THEN** the hint reads "Pa' una siesta, [R] bajo techo"; with 40 energy there is none
