## MODIFIED Requirements

### Requirement: What has been seen
The profile SHALL count the cays a player's party stood on by variant, the opening island included, and the ways off they crossed alive by. What there is to see SHALL come from the journey, its chains, its islands and the routes; routes with one name are one way off. A cay counted only by family, by a version before this, SHALL read as its standard. A cay not seen SHALL say at which miles it may stand, and that it is chosen at a fork when each of its places is one, or that a cay the player knows has another face. A way off not used SHALL name a cay the player knows that offers it (one where it stands in every run first; of any other it SHALL say that it is there sometimes), or else the mile of the first that does, and then what to look for, in its own words from its data, never its name. The prize for people met for the first time SHALL say how many of how many the player has met now, and that count, like the ones of new cays and of new ways off, SHALL have other words in each third of the way and with all of them. The secret cay SHALL be on no list, in no total and never named. A guest SHALL count the host's island only. The same with exactly 1 player, offline.

#### Scenario: Solo, the lighthouse's other face
- **GIVEN** exactly one player offline who has been at the lighthouse and never at the dark one
- **WHEN** they read the dark lighthouse's row
- **THEN** it says "Donde viste el cayo del faro hay veces que encuentras otra cosa.", and no name

#### Scenario: Solo, a way off a known cay
- **GIVEN** the same player, who left the lighthouse by raft
- **WHEN** they read the rowboat's row
- **THEN** it says "En el cayo del faro hay otra manera de salir. En el muelle queda algo lleno de agua de lluvia que todavía flota. Le falta con qué remar."

#### Scenario: A profile from before
- **GIVEN** a profile that counted three visits to the lighthouse by family alone
- **WHEN** the page opens
- **THEN** *El cayo del faro* reads "Pasaste por ahí 3 veces." and the dark one is not seen

#### Scenario: A guest on the twin bars
- **GIVEN** a host whose run opens on the twin bars and a guest who joins it
- **WHEN** both are in the run
- **THEN** each has counted the twin bars once, and the guest has not counted the crescent it built while waiting

#### Scenario: The secret cay
- **WHEN** a run ends on the secret cay
- **THEN** no list, total or prize mentions it

#### Scenario: Solo, somebody new
- **GIVEN** exactly one player offline who has met six people in earlier runs
- **WHEN** a run in which they met Marisol ends
- **THEN** the summary's prize reads "Gente nueva: Marisol." and "Llevas 7 de 25. Se van a acordar de ti, pa' bien o pa' mal."

#### Scenario: Solo, everybody
- **GIVEN** exactly one player offline who has met everybody but Marisol
- **WHEN** a run in which they met Marisol ends
- **THEN** the prize says "Ya conoces a to' el mundo. Ahora te toca colar el café." and sounds as the last of its kind, like the last cay

#### Scenario: Solo, further on
- **GIVEN** exactly one player offline who has seen four of eighteen cays
- **WHEN** a run in which they first stood on three more ends, and later one that brings the count to thirteen
- **THEN** the first says "Van 7 de 18. Hay quien da clases de geografía con menos." and the second "Van 13 de 18. Los que faltan ya se enteraron de que vienes."
