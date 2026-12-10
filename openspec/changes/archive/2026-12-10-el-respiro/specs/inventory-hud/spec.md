# Spec Delta

## ADDED Requirements

### Requirement: The no-strength line names the breather
The build site line a player with no energy reads (inventory-hud "Build site prompt", until now "Sin fuerzas: come algo.") SHALL read "Sin fuerzas: come o descansa." in Spanish and "No strength: eat or rest." in English, so the player learns that rest gives a little back; it stays short because a prompt line is at most 240 px wide. The line shows and goes exactly as before. Solo the same.

#### Scenario: Solo, no energy at a raft site
- **GIVEN** one offline player with energy 0 next to a raft site whose inputs are in
- **WHEN** the prompt is drawn
- **THEN** its lines include "Sin fuerzas: come o descansa."
