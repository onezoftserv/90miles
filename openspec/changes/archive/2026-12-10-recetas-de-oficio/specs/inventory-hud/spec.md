# Spec Delta

## ADDED Requirements

### Requirement: The lists show what this player can make
The workbench crafting list and the raft work list SHALL list only recipes the local player knows: everyone's, their background's, and those the run taught them. A recipe of another background has no row. When the local player learns a recipe the notice row SHALL read "Aprendiste: <recipe>" (English: "You learned: <recipe>"), and an item whose use teaches a recipe SHALL say "Enseña: <recipe>" on its effect line. One offline player sees the same.

#### Scenario: A solo Médico's bench
- **GIVEN** one offline Médico at the sandbar's workbench
- **WHEN** the list opens
- **THEN** it has a row for Suero casero and for Torcer soga, and none for Maracas de coco
