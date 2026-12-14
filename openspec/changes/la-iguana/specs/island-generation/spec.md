# Spec Delta

## ADDED Requirements

### Requirement: The keys' iguanas
Every rocky key (standard or quarry) and every storm key SHALL stand 2 or 3 iguanas (creatures-ai "Iguanas on the rocky key and the storm key"), which makes the iguana the storm key's only creature. They are placed after the island is built, from the creature posts, so the islands' layouts, texts and found items are the ones they were before, for every seed.

#### Scenario: The same key with its iguanas
- **GIVEN** island 5 of `storm_family` for run seed 7, generated before and after this change
- **WHEN** its island text and its pick-ups are compared
- **THEN** they are the same, and the built island now stands 2 or 3 iguanas
