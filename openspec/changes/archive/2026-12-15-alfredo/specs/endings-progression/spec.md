# Spec Delta

## ADDED Requirements

### Requirement: Doctor Alfredo in the ending
*Todos* and *Los que llegamos* SHALL hold a `pier` slot after the line that brings the party to the pier, which Doctor Alfredo arrived SHALL fill with his speech. Dead, he SHALL fill *Los que llegamos*' `empty_chair` with his open bag of expired pills; left behind, with the line about Hialeah. With nobody filling it, the slot SHALL add no page.

#### Scenario: He made it, someone did not
- **GIVEN** a party that lands with the doctor after losing Papo
- **WHEN** *Los que llegamos* plays
- **THEN** after the coffee on the pier the doctor speaks

#### Scenario: His heart gave out
- **GIVEN** a party that lands after the doctor died
- **WHEN** *Los que llegamos* plays
- **THEN** his bag of pills is on the empty chair
