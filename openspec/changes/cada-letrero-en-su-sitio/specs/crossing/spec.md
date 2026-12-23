## MODIFIED Requirements

### Requirement: Crossing HUD and telegraphs
Each peer in a crossing SHALL draw, top-centre below the day phase and clear of the sign note's place, a progress strip from the departure island to the next (the vessel at the elapsed share) and the vessel's integrity out of its maximum. Short lines show: 30 s and 10 s before a squall hit, when a fin appears (naming its side and what to do), and when a leak opens; which of them has the row is "A danger's call comes first". Hazards, flotsam, leaks and fins are drawn where the host's state puts them. While a note is up on the rider's HUD (secret-cay "Note on the HUD until the reading panel") the strip and its line SHALL stand under it, however many rows it takes, and go back when it leaves. Drawing never changes the crossing. A solo player sees the same.

#### Scenario: Solo reads the strip
- **GIVEN** a 1-player 60 s raft crossing whose raft took a squall while the player was tied
- **WHEN** the crossing reaches 30 s
- **THEN** the strip shows the raft halfway and the integrity reads 70 of 100

#### Scenario: The squall counts down
- **GIVEN** a 1-player raft crossing whose squall hits at 70 s
- **WHEN** the crossing reaches 40 s and then 60 s
- **THEN** "La raya negra viene pa'cá." shows at 40 s and "¡Amárrate, que ahí viene!" at 60 s

#### Scenario: A fin and a leak are called out
- **GIVEN** a 1-player raft crossing whose shark pass strikes on the west side at 30 s and whose raft takes debris at 40 s
- **WHEN** the crossing reaches 25 s and then 40 s
- **THEN** "¡Aleta por la izquierda! ¡Espántala!" shows at 25 s and "¡Un hueco! Tápalo." at 40 s

#### Scenario: Solo, a note from ashore
- **GIVEN** a solo rider, offline, whose HUD shows a note of two rows about the island they left
- **WHEN** the crossing's line calls a squall
- **THEN** the note, the strip and the line are all read whole, one under the other
