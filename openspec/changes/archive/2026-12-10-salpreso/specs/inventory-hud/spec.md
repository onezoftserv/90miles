# Spec Delta

## ADDED Requirements

### Requirement: Freshness on the item line
The item line SHALL name the state of the selected stack after the item's name when it is not fresh: "Pescado crudo (pasao)", "Pescado crudo (podrío)"; in English "(turning)" and "(rotten)". The effect line SHALL show what the use gives in that state. The slot's icon SHALL be tinted for pasado and for podrido food. A fresh stack and an item that never spoils show exactly as before. Solo: one offline player reads it the same.

#### Scenario: A turned fish says so
- **GIVEN** one offline player whose selected slot holds raw fish that is pasado
- **WHEN** the strip draws
- **THEN** the item line begins "Pescado crudo (pasao)" and the effect line reads hunger +15
