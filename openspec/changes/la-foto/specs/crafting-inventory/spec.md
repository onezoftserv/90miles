## ADDED Requirements

### Requirement: A found page from a later island
A found page SHALL be able to wait for a later island (`from_island`: it lies only on islands of that index or later) and to stay a one-off (`scaled_by_finds` false: a companion who finds texts does not lay it on more islands). Two rows of the table that lay the same item SHALL share its count of islands, and one item SHALL be laid at most once per island load. Ramón's photo (`foto_del_hijo`) SHALL be laid this way once a run, from island 4, beside the son's raft (`balsa_del_hijo`) or, where there is none, the empty raft (`balsa_vacia`), on the first island that has either. Solo and co-op are the same.

#### Scenario: Solo, the photo on the second reef
- **GIVEN** one offline player whose reefs all have an empty raft
- **WHEN** they reach islands 3, 4 and 5 in turn
- **THEN** only island 4 has the photo, within 6 tiles of its empty raft

#### Scenario: Tania does not double it
- **GIVEN** a run with Tania in the party (found texts at 2x)
- **WHEN** the party reaches islands 4 and 5, each with an empty raft
- **THEN** only island 4 has the photo

#### Scenario: One per island
- **GIVEN** an island 4 with both the son's raft and an empty raft
- **WHEN** it loads
- **THEN** exactly one photo lies on it, beside the son's raft
