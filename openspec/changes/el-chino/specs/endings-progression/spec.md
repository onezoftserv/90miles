# Spec Delta

## ADDED Requirements

### Requirement: El Chino in the ending
*Todos* SHALL end with a `credits` slot. El Chino arrived SHALL fill it with his narration, so the scene's last words are his. El Chino lost SHALL fill the empty chair of *Los que llegamos* with his unused internet card. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings El Chino ashore
- **GIVEN** one offline player who lands with El Chino
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and its last page is his "Fin de la transmisión"

#### Scenario: Everyone ashore
- **GIVEN** a party that lands with Papo, Dayana and El Chino
- **WHEN** *Todos* plays
- **THEN** Papo is on the beach, Dayana calls the families after the count, and El Chino has the last word
