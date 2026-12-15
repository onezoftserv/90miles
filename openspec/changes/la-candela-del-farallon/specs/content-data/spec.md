## ADDED Requirements

### Requirement: The beacon condition
Content SHALL be able to ask whether a beacon burns: the condition kind `BEACON_LIT` holds while a lit fire stands on a cell of a beacon ground (the cliff fire's data) on the island of the actor's session; with no session or island it does not hold, and `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, a beacon burns
- **GIVEN** one offline player on a rocky key with a lit fire on a cliff-top cell
- **WHEN** `BEACON_LIT` is checked for them anywhere on the island
- **THEN** it holds, and with `negate` it does not

#### Scenario: A fire on the rock
- **GIVEN** the same player with the only lit fire on plain rock
- **WHEN** `BEACON_LIT` is checked
- **THEN** it does not hold

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before

### Requirement: The cliff fire's data
The cliff fire SHALL be data (`candela_tuning.tres`): the grounds that make a beacon, the night seconds before the guard sees it, the day phases that count, and the run flag it sets. A route MAY list `sure_when` conditions under which a carrier that may not stop always stops. The content check SHALL report no beacon ground, a ground that is not land, seconds that are not positive, no phase, and a flag that is empty, has no flag line or is not among the cutter's radio flags.

#### Scenario: The cliff fire loads
- **GIVEN** the content catalog
- **WHEN** it loads `candela_tuning.tres` and `routes/fishing_boat.tres`
- **THEN** the cliff tops make a beacon, 20 s of night count, the flag `candela_farallon_vista` has a line and is a radio flag, the boat is sure while a beacon burns, and the content check reports no errors

#### Scenario: A flag the cutter does not hear
- **GIVEN** a cliff fire whose flag is not among the cutter's radio flags
- **WHEN** the content check runs
- **THEN** it reports the flag
