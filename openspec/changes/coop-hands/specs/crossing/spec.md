## ADDED Requirements

### Requirement: Vigía
A rider SHALL be able to stand watch at the bow. Each deck has a bow spot: the middle of its north edge, a quarter tile in; on a board route each rider's is the nose of their own board. A rider counts as on watch while they are aboard and untied, alive, not downed, connected, not paddling, and within 0.5 tile of their bow spot (`vigia_reach_tiles`). A rider who has counted for 2 s without a break (`vigia_stand_s`) is the lookout, and stays the lookout until they stop counting; with the watch free it goes to the first such rider in rider order. There is at most one lookout, and it serves the whole party. No button is held, and no rider starts a crossing within reach of a bow spot. The host decides who the lookout is; every peer holds the host's answer. The bow spot is marked on the deck, and the mark lights while there is a lookout. Every number is in `crossing_tuning.tres`.

With exactly 1 player the one rider can be the lookout. They can still plug a leak or shoo a fin within reach of the bow; they cannot paddle or tie down and keep the watch.

#### Scenario: Taking the watch
- **GIVEN** a raft crossing and a rider who walks to the bow spot
- **WHEN** they have stood there 2 s
- **THEN** they are the lookout on the host and on every client

#### Scenario: Nobody at the bow
- **GIVEN** a raft crossing whose riders stay at their starting spots or at the paddles
- **WHEN** the crossing runs
- **THEN** there is no lookout and every beat is warned at its usual time

#### Scenario: A tied rider keeps no watch
- **GIVEN** a lookout
- **WHEN** they tie down
- **THEN** there is no lookout

#### Scenario: A crew splits the jobs
- **GIVEN** two riders on a raft, one at the bow spot for 2 s
- **WHEN** the other holds a paddle
- **THEN** the first is still the lookout and the raft slides

#### Scenario: Solo cannot watch and paddle
- **GIVEN** a 1-player raft crossing with the rider the lookout
- **WHEN** they go to a paddle and hold it for 1 s
- **THEN** the raft slides and there is no lookout

### Requirement: The lookout's earlier warnings
While there is a lookout, the whole party SHALL be warned of each rolled beat 2 s sooner (`vigia_lead_s`):
- a shark pass's fin, its shark and its shoo point show 7 s before the strike instead of 5, and the fin's line shows from then;
- a rock or debris is called 2 s before it shows at the sea's north edge: a mark at that edge in its lane, and on the crossing's warning line "¡Piedra al frente! Rema." for a rock or "¡Palos al frente!" for debris, until the hazard itself is on the sea;
- the squall's two lines show 2 s sooner (32 s and 12 s before its hit).
When a lookout takes the watch the warning line reads "Vigía en la proa: se ve más lejos." for its usual time, unless a warning is on it. Flotsam is never called early. A beat that was called early stays called if the watch then ends. The host decides which beats were called early and sends them with the crossing's state, so every peer shows the same marks and lines. Hits, lanes, timings of the beats themselves and every other crossing rule are unchanged, and with no lookout every warning comes at its usual time. The lines are data in `crossing_text.tres`.

With exactly 1 player the one rider's watch gives the same 2 s.

#### Scenario: A rock called early
- **GIVEN** a raft crossing with a lookout and a rock due on the line at 20 s
- **WHEN** the crossing reaches 13 s
- **THEN** a mark shows at the north edge in the rock's lane and the warning line reads "¡Piedra al frente! Rema.", and at 15 s the rock itself shows and the mark goes

#### Scenario: The squall's lines
- **GIVEN** a raft crossing with a lookout and a squall's hit at 40 s
- **WHEN** the crossing reaches 8 s, and then 28 s
- **THEN** the far line shows, and then the near line

#### Scenario: Both peers
- **GIVEN** a host and a client on a raft, the client's rider the lookout, and a shark pass 9 s away
- **WHEN** the fin shows
- **THEN** it shows on both peers more than 5.5 s before the strike, and both hold that it was seen early

#### Scenario: No lookout
- **GIVEN** a 1-player raft crossing with the rider at their starting spot and a shark pass at 20 s
- **WHEN** the crossing reaches 14.8 s, and then 15.1 s
- **THEN** no fin shows, and then it shows

#### Scenario: Solo on watch
- **GIVEN** a 1-player raft crossing with the rider the lookout and a shark pass at 20 s
- **WHEN** the crossing reaches 12.9 s, and then 13.1 s
- **THEN** no fin shows, and then it shows

### Requirement: Achicador
A rider whose hold plugs a leak SHALL plug the next leak they hold within 10 s (`achique_window_s`) in half the plug time (`achique_hold_factor` 0.5: 1 s instead of 2 s). Each plug starts the 10 s again. The window belongs to the rider, not the leak: another rider still takes the whole time, and on a board route a rider's leaks are their own as before. The host keeps each rider's window and sends it with the crossing's state, and the prompt's ring fills in the time the host will take.

With exactly 1 player the one rider gets the same: their second leak within 10 s takes 1 s.

#### Scenario: A rider who is already bailing
- **GIVEN** a raft with three open leaks and a rider who has just plugged one
- **WHEN** they hold the next for 0.8 s, and then to 1 s
- **THEN** it is still open, and then plugged

#### Scenario: The window ends
- **GIVEN** a rider who plugged a leak more than 10 s ago
- **WHEN** they hold another leak for 1.5 s
- **THEN** it is still open, and after 2 s it is plugged

#### Scenario: Someone else's hands
- **GIVEN** two riders on a raft, one of whom has just plugged a leak
- **WHEN** the other holds the next leak
- **THEN** it takes the whole 2 s

#### Scenario: Solo
- **GIVEN** a 1-player raft crossing with two open leaks
- **WHEN** the rider plugs one and then holds the other
- **THEN** the first takes 2 s and the second 1 s
