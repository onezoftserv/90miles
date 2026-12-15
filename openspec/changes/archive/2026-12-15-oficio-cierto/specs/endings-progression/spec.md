## MODIFIED Requirements

### Requirement: Experiencia carry-over
At a run's end each peer SHALL keep in its profile (`user://perfil.cfg`): per skill that grows with use, 50% of the XP its player earned that run (rounded down) after a loss and 100% after a landing, added to what was carried, never past level 3; and every recipe a run taught (not a loan) that names no background. A background's own recipe a run taught (Ramón's salting, the page's caulking) SHALL last that run only, and the host SHALL pass over one that a profile still lists. The next run's player SHALL start with the carried XP (clamped by the host to level 3 and the skill's cap) and know the kept recipes. Plants identified, escape routes, NPC trust and map knowledge are not carried yet. No map knowledge, route or hiding spot from the secret cay or its pieces (secret-cay) is ever carried, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: A lost run keeps half
- GIVEN exactly one player offline, a Pescador, who earned 30 Construcción XP and 6 Pesca XP past his start
- WHEN the run is lost
- THEN the profile carries 15 Construcción XP and 3 Pesca XP, and the next run starts with Construcción 15 and Pesca 10 (his own start)

#### Scenario: Carried XP stops at level 3
- GIVEN a profile carrying 500 Pesca XP
- WHEN the next run starts
- THEN Pesca starts at 60 XP (level 3), and practice that run goes past it

#### Scenario: A taught recipe stays
- GIVEN a run that taught the player raft_amarre
- WHEN the next run starts
- THEN the player knows raft_amarre

#### Scenario: An oficio's recipe stays with the oficio
- GIVEN exactly one player offline, a Pescador, whom the run taught raft_calafateo (the Mecánico's)
- WHEN the run is lost and the next run starts
- THEN the profile does not list raft_calafateo and the Pescador cannot make it

#### Scenario: The cay leaves no trace
- GIVEN a 1-player run that found both pieces, visited the secret cay, left it by raft and died on island 5
- WHEN the next run starts
- THEN the profile holds no map knowledge, route or hiding spot from the cay or the pieces
