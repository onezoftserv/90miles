# Spec Delta

## ADDED Requirements

### Requirement: Luto on the Ánimo row
While the shown player's morale ceiling is under 100, the Ánimo row SHALL stay on show, and at the resting Ánimo tier its label SHALL read the luto word ("De luto", "In mourning") in place of "Ánimo"; a lower tier's name or the visions word takes the label as before. The row shows no number of deaths and gains no new element. It is the same for a solo player's HUD, which never has a lowered ceiling.

#### Scenario: The row names the weight
- **GIVEN** a player at full morale whose Ánimo row is hidden
- **WHEN** a teammate dies and their ceiling becomes 85
- **THEN** the row shows, its bar reads 85 or less and its label reads "De luto"; after the rite the label reads "Ánimo" again
