## MODIFIED Requirements

### Requirement: Co-op full run
CI SHALL play a whole four-player run with the host and three clients as separate headless processes connected over the network on one machine, from the lobby to the summary, and SHALL fail when any process logs an error, a check fails, or a client disagrees with the host about the game state at a checkpoint. The run includes a client that joins the run already under way, a client whose program is killed and started again, the raft's locker and stove, the fishing boat, the dolphins and the turtle where the island offers them, and the profiles each player brings. Its players build the raft with presses shorter than the raft's launch hold, it counts a player launched by a route as not ashore until the next island lands them, it fails on the island where building the raft launched anything, each island starts in calm weather, its riders lie flat through a cutter's pass, and a checkpoint whose views differ is taken once more before it fails.

#### Scenario: A whole run agrees
- **WHEN** the co-op full run plays seed 1 with four players through every island and crossing
- **THEN** every process reaches the summary, every checkpoint comparison agrees, every profile counted the landing, and every process exits 0

#### Scenario: A desync fails the run
- **WHEN** a client shows a creature, pick-up, meter, item, fitting, locker stack or sighting different from the host's at a checkpoint
- **THEN** the run prints the difference and exits non-zero

#### Scenario: A crash and a late join
- **WHEN** client 2's program is killed on island 4 and client 3 joins on island 2
- **THEN** client 2's player comes back with everything it carried, client 3's player brings its keepsakes and boost once, and the party plays on to the summary

#### Scenario: Building never launches the raft
- **WHEN** the party holds interact on the raft site until the raft stands, and the raft appears on the host before a client sees it
- **THEN** every press is shorter than the raft's launch hold, so a press that reaches the finished raft lets go before it launches; the island and the count of crossings started are the same after the build as before it, or the run fails there with that reason

#### Scenario: At sea is not ashore
- **WHEN** a player rides a crossing (or waits, launched, for the others)
- **THEN** the run does not count them ashore, so it starts no island's steps until the next island has landed every player

#### Scenario: A squall from the sea
- **WHEN** a crossing's squall beat starts a squall that is still up when the party lands
- **THEN** the run ends it as the island starts (its weather is pinned calm), so the dolphins, Vieja and the boat are asked for in calm weather

#### Scenario: The cutter's last pass
- **WHEN** a crossing the run plays at its rolled sea holds a cutter's pass (the final crossing always does)
- **THEN** every rider aboard lies flat (tied) from the launch until the pass is over, so the beam never spots the raft and the run reaches its landing; then they sit up

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** this check does not apply; the run bot's whole solo runs cover it
