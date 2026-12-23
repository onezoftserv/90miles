# Spec Delta

## ADDED Requirements

### Requirement: Sunken vault data
A POI MAY be a vault under water (`sunken_vault` on its data): how many of the island's the party may open, the seconds and reach of the dive that opens it, what it holds, its name and what is seen of it in both languages, and its frames. The content check SHALL report a sunken vault on a POI that does not stand, a pick count, dive time or reach that is not positive, one that holds nothing, a row that is not an item with one positive count, a missing name or note in either language, and a missing sheet. Its items are checked as references. Adding a sunken vault to another island is a data change.

#### Scenario: The yachts load
- **GIVEN** the content catalog
- **WHEN** it loads the six yachts
- **THEN** each asks 3 s and allows 3 of the set, and the content check reports no errors

#### Scenario: An unusable vault
- **GIVEN** a POI that does not stand, with a sunken vault of no picks, no contents, no English note and no sheet
- **WHEN** the content check runs
- **THEN** it reports five errors
