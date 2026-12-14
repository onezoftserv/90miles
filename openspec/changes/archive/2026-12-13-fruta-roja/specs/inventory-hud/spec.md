# Spec Delta

## ADDED Requirements

### Requirement: An unknown plant on the HUD
For an unknown plant its party does not know, the selected item's line SHALL show the look's name, the use key and verb, and "¿Qué hará?" in place of the effect line; "lo necesita más" never shows for it. The bag slot shows the look's icon. Once the plant is identified the same slot, line and card show its real name, icon and effects without being reselected.

#### Scenario: Solo, the line tells nothing
- **GIVEN** one offline player with an unidentified noni selected
- **WHEN** the HUD shows its line
- **THEN** the line holds the look's name and "Comer" and no meter change
