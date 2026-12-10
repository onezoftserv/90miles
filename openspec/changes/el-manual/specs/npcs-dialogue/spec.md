# Spec Delta

## ADDED Requirements

### Requirement: Tito throws a line
Tito's trade data SHALL hold a favour row `cabo` ("Te tiro un cabo"), stock 1 a run, whose one effect lends the buyer, and the buyer alone, a recipe no player starts with (`raft_amarre`, the sailor's lashing: a mend at the raft, usable on his reef) for 2 makes. It is paid for and priced like any favour row, and with exactly 1 player offline the lone player buys it for themselves.

#### Scenario: The row
- **GIVEN** Tito's trade data
- **WHEN** its rows are read
- **THEN** `cabo` is a favour with stock 1 and one TEACH_RECIPE effect with param `lend`, a count of 1 or 2 and a `taught_only` recipe, and its row text fits the trade panel

#### Scenario: Bought, solo
- **GIVEN** 1 player, offline
- **WHEN** the row's effect is applied to them as the trade does
- **THEN** they can open the lashing mend twice
