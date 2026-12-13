# Spec Delta

## ADDED Requirements

### Requirement: Marisol in the ending
*Todos* SHALL end with a `baby` slot after its credits, which Marisol arrived SHALL fill with the baby's name (Esteban, like his father) as the last line of the credits. Marisol lost SHALL fill *Los que llegamos*' `empty_chair` with her coconut. With nobody filling it, the slot SHALL add no page.

#### Scenario: She arrives
- **GIVEN** a lone balsera who lands with Marisol
- **WHEN** *Todos* plays
- **THEN** its last page names the baby

#### Scenario: Everyone ashore
- **GIVEN** a party that lands with El Chino, Tania and Marisol
- **WHEN** *Todos* plays
- **THEN** El Chino's and Tania's credits come first and the baby's name is last
