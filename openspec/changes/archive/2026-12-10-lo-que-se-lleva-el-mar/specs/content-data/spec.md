# Spec Delta

## ADDED Requirements

### Requirement: Items that stay in the hand at sea
`ItemData` SHALL carry `kept_overboard` (default false). An item with it set never leaves the hand of a rider who falls into the sea on a crossing. Keepsakes never drop whatever the flag says. The knife sets it.

#### Scenario: The knife is flagged
- **GIVEN** the shipped content
- **WHEN** the knife's data is read
- **THEN** `kept_overboard` is true, and the rope's is false
