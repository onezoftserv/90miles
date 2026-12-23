## MODIFIED Requirements

### Requirement: Smoke inland
While somebody on the island whom this peer's player has not met stands out of the view, the player's HUD SHALL show one wisp of smoke at the view's edge, where the line from the view's centre to them leaves its own frame, which starts right under the rows at the top: the nearest first, then the next. A person is met once the player has been within `met_tiles` (9) of them with them in view, and everyone within `camp_tiles` (10) of that person is met too. The smoke says that somebody is there, not who. There is none for a person whose data says they hide, in weather that keeps patrols in port or blinds sight, for a player at sea, held or taken, or under a screen, and it never covers a HUD window, an arrow or what the player is saying, and up to four rows of speech over the player's head do not move it, in normal or in large letters. On the first `lines_a_run` (2) islands where it shows, the player remarks on it once, in a bubble only that peer sees. Each peer draws its own; nothing is sent and the simulation never changes. The numbers are data (`smoke_sign_tuning.tres`).

#### Scenario: Solo, somebody across the island
- **GIVEN** one offline player landing on an island where Ramón stands 40 tiles east
- **WHEN** 12 s pass
- **THEN** smoke climbs at the view's east edge and the player says "Mira ese humo. Por allá hay gente."

#### Scenario: Solo, met
- **GIVEN** that player
- **WHEN** they walk up to him, and later back to the beach
- **THEN** his smoke is gone and does not come back, and the next person's shows if there is one

#### Scenario: Somebody who hides
- **GIVEN** an island where only El Chino crouches in the brush
- **WHEN** a player lands
- **THEN** there is no smoke

#### Scenario: Two players
- **GIVEN** a host and a client on the same island, both far from its one person
- **WHEN** the host's player meets them
- **THEN** the host's smoke goes and the client's stays

#### Scenario: Solo, somebody to the north
- **GIVEN** one offline player with somebody unmet beyond the view's north edge
- **WHEN** the player says something four rows long
- **THEN** the smoke's sign stands right under the goal's row, clear of the words, and has not moved
