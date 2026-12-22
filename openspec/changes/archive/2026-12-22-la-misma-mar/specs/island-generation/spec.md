## MODIFIED Requirements

### Requirement: Unknown plants on the islands
The host SHALL lay 3 to 4 unknown plants on every journey island once it is built, and none on an off-graph island: ordinary pick-ups on dune and scrub cells a player can walk to from the landing, at least 6 steps from it and 3 tiles apart, never on a cell the layout lays a pick-up on (beach cells when there are too few). On half the islands one of them is the manchineel; the rest are drawn by spawn weight among the other unknown plants. They are rolled from the island's seed with dice of their own, on cells nothing else is laid on, so nothing else on the island moves and its hash is unchanged; what the party left on the island before SHALL count for nothing, so the same run seed grows the same plants on the same cells; they are not scaled by party size and never laid again on the same island. The numbers live in the identification data table.

#### Scenario: Solo, the sandbar has plants
- **GIVEN** one offline player arriving on the sandbar
- **WHEN** its pick-ups are laid
- **THEN** 3 or 4 unknown plants lie on its dune and scrub, each reachable on foot

#### Scenario: Nothing else moves
- **GIVEN** an island built from the same seed with and without the plants
- **WHEN** their other pick-ups are compared
- **THEN** every other pick-up lies on the same cell with the same count

#### Scenario: Not on the secret cay
- **WHEN** the party reaches the secret cay
- **THEN** no unknown plant is laid there

#### Scenario: Solo, whatever was left behind
- **GIVEN** one offline player who leaves the sandbar littered in one run and bare in another of the same seed
- **WHEN** they land on the coast cay
- **THEN** the same unknown plants stand on the same cells in both
