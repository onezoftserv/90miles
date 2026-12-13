# Spec Delta

## ADDED Requirements

### Requirement: Tania in the ending
Tania arrived SHALL fill *Todos*' `credits` slot after El Chino's lines, so both narrate and her sign-off is last. *Los que llegamos* and *Solo* SHALL end with a `last_wall` slot, which Tania lost SHALL fill with the last thing she wrote on the post's wall, the final screen. With no companion filling it, the slot SHALL add no page.

#### Scenario: Both narrators ashore
- **GIVEN** a party that lands with El Chino and Tania
- **WHEN** *Todos* plays
- **THEN** El Chino's credits come first and Tania's hashtags are last

#### Scenario: A lone balsero who lost her
- **GIVEN** one offline player who lands after Tania drowned
- **WHEN** the ending is picked
- **THEN** it is *Solo*, and its last page is her wall
