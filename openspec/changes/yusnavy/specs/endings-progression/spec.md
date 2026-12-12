# Spec Delta

## ADDED Requirements

### Requirement: Yusnavy in the ending
*Todos* SHALL have an `inning` slot after the party's last words and before the credits. Yusnavy arrived SHALL fill it: he throws a stone out to sea and calls the end of the ninth. Yusnavy lost SHALL fill the empty chair of *Los que llegamos* with his patched ball. With no companion filling it, the slot SHALL add no page.

#### Scenario: A lone balsero brings Yusnavy ashore
- **GIVEN** one offline player who lands with Yusnavy
- **WHEN** the ending is picked
- **THEN** it is *Todos*, and it has his "Fin del noveno"

#### Scenario: With El Chino
- **GIVEN** a party that lands with Yusnavy and El Chino
- **WHEN** *Todos* plays
- **THEN** Yusnavy's inning comes before El Chino's credits, and El Chino has the last word
