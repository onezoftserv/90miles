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
