## MODIFIED Requirements

### Requirement: Capture outcome
On a whole-party capture on an island (solo: the only player), `la_captura` SHALL play with Rodríguez. If the persuasion check passes, the party is released at the next island. Otherwise the party restarts the previous island, each player keeping their items except fire sources (items that can light a fire); keepsakes are always kept. Whoever `la_captura` sends back SHALL have been fed at the station: each living player lands there with thirst at least 70 and hunger at least 50, a jabita of 2 milordos and 1 compote (the data of Taken captives) in their bag or, with no room, at their feet, and a line that says so; it is that island's jabita for them. Their energy and health stay as they were. A party released onward, set down where it was caught or sent back by the Americans gets none of this. On an island visit that a whole-party capture began (a restart or a release) and that no crossing has left since, a capture whose check fails does not send the party back again: it follows A second capture on one visit. A whole-party capture during the final crossing follows Capture on the final crossing instead. A captive taken while a player is still free follows Taken captives. Every outcome ends with Rodríguez saying he is off to port, and The patrol stands off after a capture follows. (Changes docs/GAME_DESIGN.md §9.)

#### Scenario: Persuasion succeeds
- **GIVEN** every player is captured, and a captured Médico has morale 65
- **WHEN** the `la_captura` scene plays with Rodríguez
- **THEN** the party is released at the next island

#### Scenario: Solo Médico talks their way out
- **GIVEN** a 1-player run on the sandbar whose only player is a Médico with morale 65
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check passes and the player is released on the coast cay

#### Scenario: Solo capture fails
- **GIVEN** a 1-player run on island 3 whose only player is a Pescador with morale 40, carrying a knife, 3 rope, a lighter and the Foto de la familia keepsake
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check fails (morale 40 < 60, no Maestro or Médico), and the player restarts island 2 holding the knife, the 3 rope and the Foto, without the lighter

#### Scenario: A final-crossing capture skips the scene
- **GIVEN** a 1-player run whose only player is captured during the final crossing
- **WHEN** the capture is resolved
- **THEN** `la_captura` does not play and no persuasion check is rolled

#### Scenario: A good plea outranks staying
- **GIVEN** a 1-player run restarted on the sandbar by a capture, whose player is now a Médico with morale 65
- **WHEN** a soldier captures the player again on that visit
- **THEN** the check passes and the player is released on the coast cay

#### Scenario: Solo, sent back with something to drink
- **GIVEN** a 1-player run caught on the sandbar with morale 40, thirst 40, hunger 30, energy 18 and a lighter
- **WHEN** `la_captura` sends the player back
- **THEN** they stand on the sandbar's beach with thirst 70, hunger 50, energy as it was, 2 milordos and a compote, without the lighter and with no raft, and they read what the station gave them

#### Scenario: Caught again before a crossing
- **GIVEN** that player, caught again on the same visit with thirst 40 and the check failing
- **WHEN** the scene sets them down on the beach
- **THEN** their thirst is still 40 and they are given no jabita

#### Scenario: A bag with no room
- **GIVEN** a 1-player run whose bag is full
- **WHEN** `la_captura` sends the player back
- **THEN** the 2 milordos and the compote lie at their feet on the island they are sent to

#### Scenario: Each with their own
- **GIVEN** a host and a client caught together on the coast cay
- **WHEN** `la_captura` sends them back to the sandbar
- **THEN** both have drunk, each carries a jabita, both peers are told, and a friend rowed away later on the sandbar is set ashore there with no second one
