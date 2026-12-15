# Spec Delta

## ADDED Requirements

### Requirement: Cloth gloves are made at the bench
The bench SHALL make cloth gloves from one cloth with a blade as the tool. Worn gloves SHALL keep shielding the hand from the oyster cut, and gloves carried but not worn SHALL NOT. Solo alternative: none needed; one player finds the cloth and the blade alone.

#### Scenario: Solo, gloves from a rag
- **GIVEN** exactly one offline player at the sandbar's bench with the sandbar's knife and a cloth
- **WHEN** they make the gloves, put them on and pull an oyster
- **THEN** the cloth is spent, the knife stays, and the oyster comes off without bleeding

### Requirement: Every item has a source or a named wait
The item-sources check SHALL count the loot of the places that dress the islands (parajes) as a source, early when the place dresses an island with a workbench.

#### Scenario: Oysters have a source
- **WHEN** the item-sources check runs
- **THEN** oysters are found through the dogtooth rock, and gloves and sunglasses are found without a waits-on entry
