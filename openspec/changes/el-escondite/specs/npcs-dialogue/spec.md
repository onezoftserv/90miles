## ADDED Requirements

### Requirement: El Chino hides in the mangrove's roots
El Chino SHALL also stand on a mangrove key, either look, when the party lands there before he has stood anywhere else that run and while fewer than three companions have stood. He stands in the roots, on the free root cell nearest the hideout's anchor that a player can walk to. Where the companion lot places him is unchanged (the coast cay, island 2), so a run that met him there finds the hideout empty. He joins on a talk. Solo: one player meets him and he joins them.

#### Scenario: Solo, hiding in the roots
- **GIVEN** one offline player in a run whose companion lot did not pick El Chino
- **WHEN** the party lands on the mangrove key as island 3
- **THEN** El Chino stands on a root cell one cell from the hideout's anchor, and a talk with him has him join

#### Scenario: Solo, met on the coast cay first
- **GIVEN** one offline player in a run whose companion lot stood El Chino on the coast cay
- **WHEN** the party lands on the mangrove key as island 3
- **THEN** nobody stands at the hideout, and its stash lies there

#### Scenario: Three companions already
- **GIVEN** a run in which three companions have stood before the party reaches the mangrove key
- **WHEN** the party lands there
- **THEN** El Chino does not stand at the hideout

#### Scenario: A client sees him
- **GIVEN** a host and a client (with 1 player the host's own placement is the whole case)
- **WHEN** the party lands on the mangrove key with El Chino at the hideout
- **THEN** the client shows him at the host's position under the same node name

### Requirement: A rule that stands its NPC in the roots
A spawn rule MAY name the mangrove roots among the terrains its NPC stands on, and the host SHALL then stand the NPC on the nearest free cell of those terrains, roots included. A rule that names no terrain SHALL still stand its NPC on dry ground only, never in the roots, and a rule that names only dry terrains stands it where it stood before. Solo: the same with one player.

#### Scenario: Roots named
- **GIVEN** a generated mangrove key and a rule naming the roots beside a POI anchored in the roots
- **WHEN** the host picks the NPC's cell
- **THEN** it is a root cell one cell from the anchor

#### Scenario: No terrain named
- **GIVEN** the same key and a rule naming no terrain beside the same POI
- **WHEN** the host picks the NPC's cell
- **THEN** it is dry ground, never a root cell

### Requirement: El Chino's greeting in the roots
On the mangrove key El Chino's greeting SHALL open with a line of its own about hiding in the roots from the launch, the rest of his greeting unchanged. Anywhere else his greeting plays as before. Solo: the one player hears it.

#### Scenario: Solo, the roots
- **GIVEN** one offline player on the mangrove key with El Chino at the hideout
- **WHEN** they talk to him for the first time
- **THEN** his first line speaks of the roots, and his other greeting lines follow

#### Scenario: Solo, the scrub
- **GIVEN** one offline player on the coast cay with El Chino in the scrub
- **WHEN** they talk to him for the first time
- **THEN** his greeting opens as before

### Requirement: El Chino waits crouched
While El Chino stands waiting to be met, on the coast cay or in the roots, every peer SHALL draw him crouched, in his own look's crouch frame. His figure in the talk panel SHALL stand. Once he joins, the companion who walks with the party SHALL be drawn standing, as every companion is. This is drawing only: where he stands and what he does are unchanged. Solo: the one player sees him crouched.

#### Scenario: Solo, crouched in the scrub
- **GIVEN** one offline player on the coast cay with El Chino standing there
- **WHEN** his figure is drawn
- **THEN** it is his look's crouch frame, and the talk panel shows his standing frame

#### Scenario: He stands up to walk
- **GIVEN** the same player after El Chino joined them
- **WHEN** the companion walking with the party is drawn
- **THEN** it is drawn in his standing look
