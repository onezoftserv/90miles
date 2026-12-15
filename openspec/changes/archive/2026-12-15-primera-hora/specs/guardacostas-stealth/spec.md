## MODIFIED Requirements

### Requirement: A seen launch is a spot
A launch that would be seen SHALL first be a warning: the first press refuses with the line for its case ("Si zarpas ahora, te ve la lancha y viene." by day, "Con la luz encima te ven y vienen. Espera." in a searchlight), spends nothing and raises no alert. A second press by the same player within 6 s of the island's time is the seen launch. A seen launch SHALL NOT start: nothing is spent, the vessel stays on the beach and no rider leaves. The boat that saw it raises an alert on land on the starter, cause `launch`, as for any spot of a player on land: it lands its squad when it has one and none is ashore, otherwise it locks on or searches. When several boats see it, the first by member index raises it. With exactly 1 player, the shore squad hunts that player, and a capture follows "Capture outcome".

#### Scenario: Solo warned first
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather with a built raft at 100
- **WHEN** the player asks to launch once
- **THEN** nothing is seen, no alert is raised, the raft stays at 100 and the notice reads "Si zarpas ahora, te ve la lancha y viene."

#### Scenario: Solo spotted at launch
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather with a built raft at 100 and no squad ashore
- **WHEN** the player asks to launch twice within 6 s
- **THEN** the raft stays at 100 on the beach, the player stays on the island, and the patrol boat docks and lands its squad, whose search starts at the player's cell

#### Scenario: A press long after the warning
- **GIVEN** the same run, the player warned once
- **WHEN** they ask to launch again 6.5 s later
- **THEN** it is a new warning and nothing is seen

#### Scenario: Co-op party spotted
- **GIVEN** a 2-player run on the sandbar by day with a built raft and both players beside it
- **WHEN** the client asks to launch twice
- **THEN** neither player leaves, the alert names the client's player, and both peers see the boat dock

### Requirement: Vigilance rises with the stay
Each island SHALL have a vigilance level that rises with the party's stay there while a raft is on its beach (`CreatureWorld.stay_s`, every island, the first included): level 1 at the patrol data's first `vigil_after_s`, level 2 at the second. The stay holds while a launch from the raft would wait for the dark (a boat would see it and its searchlight is off in this phase, the rule the objective row reads), so waiting as the row says is not counted; at night and in a squall it runs. No level rises inside the landing grace. The host decides it; each patrol boat carries it as its synced `vigilance`. With exactly 1 player the same holds.

#### Scenario: Solo, a long stay
- **GIVEN** a run with exactly 1 player, offline, on an island with one patrol boat and a raft on the beach
- **WHEN** the stay reaches the first threshold, then the second
- **THEN** the boat's vigilance is 1, then 2, and it was 0 before the first

#### Scenario: Building is not waiting
- **GIVEN** a solo player on the first island with no raft built
- **WHEN** time passes
- **THEN** the stay does not grow; once a raft is on the beach it grows with time at night

#### Scenario: Waiting for the dark is not waiting
- **GIVEN** a solo player on the sandbar at 14:00 in calm weather with the raft built and the row reading "Espera la noche pa' zarpar"
- **WHEN** 5 s pass, then 5 s at night, then 5 s at 14:00 in a squall
- **THEN** the stay does not grow by day, and grows 5 s at night and 5 s in the squall

#### Scenario: Just landed
- **GIVEN** an island reached by a crossing, with a stay past both thresholds
- **WHEN** less than `landing_squad_grace_s` has passed since the landing
- **THEN** the vigilance is 0

### Requirement: Telling the player the watch has tightened
The first time a boat is in sight at a higher level, its loudhailer SHALL call that level's line from `vigil_lines_es` or `vigil_lines_en` (formal Spanish, an official notice). The line says what the level brings: the second level's line announces the search of the coast its sweep makes, and no line claims that every departure will be stopped. The horizon chip SHALL show one lit pip per level under it, as the landing warning's pips. Both read only synced state and never change the simulation.

#### Scenario: The line and the pips
- **GIVEN** a solo player and a boat out of sight when the vigilance reaches 1
- **WHEN** the boat comes into sight, and later is on the horizon at level 2
- **THEN** the level 1 line is shown once when it comes into sight, and the horizon chip shows two lit pips

#### Scenario: The second level says the search
- **GIVEN** the shipped patrol boat
- **WHEN** its second level's line is read
- **THEN** it says "Se procederá a registrar la costa." and nothing about departures

## ADDED Requirements

### Requirement: The guard's lessons tell the real rules
The patrol boat's first-sighting line SHALL teach what the boat watches by day: the water and smoke ("La lancha. De día vigila el agua: ni nades ni hagas humo."), never to crouch. The shore soldier's hint SHALL say that he outruns a run and follows tracks, and how to lose him: out of sight, into the water or far away before hiding. Both stay true to the data: a test holds the soldier's chase speed above the player's run. Solo and co-op read the same lines.

#### Scenario: The boat's first lesson
- **GIVEN** a solo player, offline, who has never seen the patrol boat
- **WHEN** it first comes within sight
- **THEN** the bubble reads "La lancha. De día vigila el agua: ni nades ni hagas humo."

#### Scenario: The soldier's hint
- **GIVEN** the shipped shore soldier and patrol boat
- **WHEN** the soldier's hint is read
- **THEN** it begins "No le ganas corriendo" and names the tracks, and the soldier's chase speed (6.5 tiles/s) is above the run (6)
