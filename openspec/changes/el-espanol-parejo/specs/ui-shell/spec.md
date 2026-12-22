## ADDED Requirements

### Requirement: Un solo español
The game's Spanish SHALL be written one way in every data text and menu, the clean speech variants included. A dropped d SHALL leave no mark (*mojao*, *podrío*, *mojá*), while *pa'*, *na'*, *to'*, *to'a* and *'tá* keep theirs. Speech inside a text SHALL be in «». A thing SHALL have one name: the squall *la turbonada*, the hurricane *el ciclón* and its island *el cayo de la tormenta*, the torch *el mechón*, glasses *espejuelos*, a radio set *el radio*. The HUD's words SHALL be spoken ("pa'l pozo"), while menus, notices and official papers keep standard Spanish. Where a recipe's description counts a material, the count SHALL be the one the recipe takes.

#### Scenario: One Spanish across the data
- **WHEN** every Spanish text of the resources and the menus is read
- **THEN** none has an apostrophe for a dropped d, a straight quote around speech, or a second name for the squall, the storm's island, the torch, the glasses or the radio

#### Scenario: A recipe's words count its materials
- **WHEN** a recipe's Spanish description says a number of sticks, ropes, tubes, rags, nails or tarps that the recipe takes
- **THEN** the number is the recipe's own, so the sail says two sticks

#### Scenario: A solo player reads the screens around a run
- **WHEN** one offline player opens Recuerdos after a few runs and reads the end of a run, in Spanish
- **THEN** no line is in English

#### Scenario: A prompt reads as a sentence
- **WHEN** a solo player stands by a palm, then by a lit fire
- **THEN** the prompts read "[E] Trepar la mata de coco" and "[E] Apagar la fogata"

## MODIFIED Requirements

### Requirement: The broken well's prompt
At a broken well the interact prompt SHALL say what it needs: with a rope in the player's inventory "Amarrar soga nueva al cubo" ("Tie a new rope to the bucket") with the hold's ring, and without one "Falta una soga pa'l pozo" ("Needs a rope for the well"), on which a press does nothing. Once the well is fixed the prompt is the lighthouse well's own. With exactly 1 player, offline, the lone player reads the same.

#### Scenario: Solo reads what the well needs
- **GIVEN** a 1-player run, offline, at the broken well of the dark lighthouse with no rope
- **WHEN** the prompt is drawn, then the player picks up a rope and it is drawn again
- **THEN** it reads "Falta una soga pa'l pozo" first and "Amarrar soga nueva al cubo" with the hold's ring after

#### Scenario: Fixed, it draws
- **GIVEN** the dark lighthouse's well fixed
- **WHEN** a player stands at it with the bucket up
- **THEN** the prompt is the lighthouse well's draw

### Requirement: The prompt while a creature holds you
While a creature holds the local player, the interact prompt SHALL show over their head the interact key and how to get free ("Zafarse: dale seguido" / "Break free: keep tapping"), in place of any other prompt, and SHALL go as soon as they are free.

#### Scenario: Solo held by a crocodile
- **GIVEN** one offline player grabbed by a crocodile beside a driftwood pick-up
- **WHEN** the drag begins
- **THEN** the prompt shows the key and "Zafarse: dale seguido", not the driftwood

### Requirement: Eyes closed
While this peer's own player rests, its screen SHALL be covered by the screen fade (`ScreenFade.fade_out`, held for as long as the rest lasts, past the fade's safety time): a warm dark for a siesta or a wait for the dark, night blue for sleep (`rest_tuning.tres`). The cover hides the picture and the whole HUD, so the player sees no creature, no boat, no warning and no prompt; sound is unchanged. Over the cover and under the run menu, drawn on the same screen as the cover (not in the world's picture under it), the peer reads the hour now (which runs as fast as the night does), what it is doing ("Echando una siesta…", "Esperando la noche a la sombra…" or "Durmiendo…"), the party count in a party of two or more ("X de N durmiendo" asleep, "X de N descansando" in a siesta or a wait), and "Cualquier tecla pa' levantarte", with three small "z" rising and fading beside the title. No hint or short line shows through a cover that is not the rest's own (travel, the run's end). Any key, button or mouse press asks the host to get the player up. When the rest ends the cover clears in `open_eyes_s`, and a reason from the host shows as one line for `note_s` seconds. Every peer draws a small "z z" over each resting body. This is drawing only: it changes nothing on the host. One offline player sees all of it on their own screen.

#### Scenario: Solo closes and opens their eyes
- **GIVEN** one offline player who starts a siesta
- **WHEN** 0.6 s pass, then 8 s more, then they press a key
- **THEN** the screen is fully covered after 0.6 s and still covered 8 s later, the title reads "Echando una siesta…", and after the press the cover clears and the mark over the body is gone

#### Scenario: The lines are seen in a real run
- **GIVEN** one offline player on the first island, under the hut at night, in the game's shell
- **WHEN** they lie down to sleep
- **THEN** the cover closes, and over it, on the same screen, they read the hour, "Durmiendo…" and "Cualquier tecla pa' levantarte"; when they get up the lines go and the cover clears

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, or a standard island whose chain has one (the shipwreck reef), this peer's own player SHALL say it once in a bubble only this peer sees (or, with no standing player of its own, the notice row shows it). Any other island says nothing, and a variant never says the standard's. A joiner hears it on joining. The map page names a variant by its name. Nothing is sent. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands in the dark
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "Esa casa 'tá a oscuras... Aquí no queda nadie." once, and the map page names the island "El faro a oscuras"

#### Scenario: The standard lighthouse says nothing
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said

#### Scenario: Nobody standing to say it
- **GIVEN** a peer whose own player cannot speak (dead, downed or lying at 0 health) when its island turns out to be the dark lighthouse
- **WHEN** the HUD steps
- **THEN** the notice row shows the line and no bubble is drawn

#### Scenario: Solo lands on the shipwreck reef
- **GIVEN** a 1-player run, offline, landing on the standard `wreck_freighter`, with the freighter out of the picture to the east
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "Allá pa'l este se ve un carguero trepao en el arrecife. Ahí adentro algo bueno tiene que quedar." once
