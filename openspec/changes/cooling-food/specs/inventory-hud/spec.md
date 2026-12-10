# Spec Delta

## ADDED Requirements

### Requirement: The effect line names the cooling
The selected item's effect line SHALL name a use's lowering of Calor with the meter's word and the signed amount, after the use's other effects ("Calor -20", English "Heat -20"), cut at the row's 50 glyphs like any line. Solo the same.

#### Scenario: Solo selects a coconut
- **GIVEN** one offline player with a knife and a coconut, thirst, hunger and energy at 50
- **WHEN** the coconut is selected
- **THEN** the effect line reads "Sed +15 · Hambre +5 · Energía +10 · Calor -20"
