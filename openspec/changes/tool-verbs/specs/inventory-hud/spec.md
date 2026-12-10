# Spec Delta

## MODIFIED Requirements

### Requirement: Selection is not holding
The selection SHALL never change what a creature counts as the item a player holds, nor which items a recipe, a use or a theft reads: held food stays the first food slot (creatures-ai), whichever slot is selected, and a tool a recipe or a use asks for works from any slot. The selection decides one thing beyond the use button: the item in the selected slot is the tool in hand for the interact verb (player-movement "The tool in hand"). Solo the same.

#### Scenario: A gull and a selected knife
- **GIVEN** a solo player holding a coconut in screen slot 3 and a knife in screen slot 1, with slot 1 selected
- **WHEN** a gull swoops on held food
- **THEN** it takes the coconut, exactly as it would with slot 3 selected

#### Scenario: Solo, the selection is the hand
- **GIVEN** one offline player carrying a coconut and a machete
- **WHEN** they select the machete, and then the coconut
- **THEN** the machete is in hand after the first and the coconut after the second, on the next frame the strip shows

## ADDED Requirements

### Requirement: The prompt names the tool's verb
The interact prompt SHALL show the verb the item in the local player's hand gives on its target, in place of the target's own verb, and its hold ring SHALL fill over the hold that tool leaves. With no tool verb it shows the target's own verb and hold. The words come from `hud_text.tres` in Spanish and English. Solo the same.

#### Scenario: Solo, the shovel-oar at a buried cache
- **GIVEN** one offline player beside a buried cache
- **WHEN** nothing that digs is selected, and then a shovel-oar is
- **THEN** the prompt reads "[E] Escarbar la arena removida" and then "[E] Cavar la arena removida" (English: "[E] Scrabble at the disturbed sand", "[E] Dig up the disturbed sand")

#### Scenario: Solo, the machete at a palm
- **GIVEN** one offline player beside a palm with a machete selected
- **WHEN** the prompt shows
- **THEN** it reads "[E] Tumbar coco de la mata" and the ring fills in 1 s, not 2 s
