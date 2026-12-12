# Spec Delta

## ADDED Requirements

### Requirement: Dayana in the ending
*Todos* SHALL carry a `phone` slot after the head count. Dayana arrived SHALL fill it: on the pier she borrows a phone and calls everyone's family. Dayana lost SHALL fill the empty chair of *Los que llegamos* with her rag and aloe. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings Dayana ashore
- **GIVEN** one offline player who lands with Dayana
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and after "Esta vez la cuenta da" she calls the families

#### Scenario: Dayana died
- **GIVEN** two players who land after Dayana died
- **WHEN** the ending is picked
- **THEN** it is *Los que llegamos*, and her rag and aloe lie on the empty chair
