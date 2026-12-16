# Spec Delta

## ADDED Requirements

### Requirement: A loot row laid last
A spawn row in a POI's loot MAY be marked to be laid last (`laid_last`). On a generated island, such a row SHALL be laid:
- after every placed POI's other loot, the chain's ambient rows and the island's starters;
- with the dice the island's ambient pick-ups use;
- around the anchor of the POI it belongs to, by the row's own terrain, distance and spacing rules, on cells no other pick-up holds.

It SHALL lay as many of its units as fit, none when none do, and it SHALL never fail the island's attempt.

A POI that is not placed on an island lays none of its rows, last or not.

An unmarked row is laid as before, so adding a row laid last moves no POI, starter, pick-up or route of an island that was already generated.

A hand-drawn island's own pick-ups and a paraje's loot are not touched by the mark.

Data only: no script change is needed to mark another row. Solo alternative: none needed; generation does not read the party.

#### Scenario: A late row moves nothing
- **GIVEN** a chain whose signature POI gains a loot row marked to be laid last
- **WHEN** islands are generated for the same run seeds before and after the row is added
- **THEN** every POI, starter, earlier pick-up and route is the same, and only the new row's pick-ups are added

#### Scenario: A late row with no room
- **GIVEN** a POI loot row laid last whose terrain rule matches no free cell near its POI
- **WHEN** the island is generated
- **THEN** the row lays nothing, and the attempt is not rejected for it
