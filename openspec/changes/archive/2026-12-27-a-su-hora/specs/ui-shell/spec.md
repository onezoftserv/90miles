## ADDED Requirements

### Requirement: The sky's words wait for open eyes
What this peer's own player says of a squall felt coming, of the norte and of a weather that starts SHALL wait while their screen is covered, as with a sleeper's eyes closed. Once it is clear the player SHALL be told of what still holds, once: a squall still coming, the norte's level as it is now, the weather there is. What passed meanwhile SHALL NOT be told. The far rumble SHALL sound at once all the same. Solo, offline, the same.

#### Scenario: Solo, a norte that built overnight
- **GIVEN** exactly one player, offline, asleep while the norte rises by two levels
- **WHEN** they open their eyes
- **THEN** they say the line of the level it has reached, once

#### Scenario: Solo, a squall slept through
- **GIVEN** exactly one player, offline, asleep while a squall starts and ends
- **WHEN** they open their eyes
- **THEN** nothing is said of it

### Requirement: A place seen from the water waits for clear air
A landing line that names the way to a place SHALL wait while the weather blinds the player (fog, a squall), its time to go stale standing still, and be said once the air clears. While a hurricane closes the sea it SHALL NOT wait. A line that names no way SHALL be said in any weather. Solo, offline, the same.

#### Scenario: Solo, landing in fog
- **GIVEN** exactly one player, offline, who lands in fog on the reef with the blue hole
- **WHEN** the fog lifts
- **THEN** they tell then of the hole and the way to it, and not before

### Requirement: By then the way is from where they stand
A landing line that waited for clear air SHALL name the way from where the player stands by then. It SHALL go unsaid once they came within 9 tiles of the place or, when its words hold one fixed way, went that far from the landing. Solo, offline, the same.

#### Scenario: Solo, there before the fog lifts
- **GIVEN** exactly one player, offline, who lands in fog on the reef with the blue hole and walks to it
- **WHEN** the fog lifts
- **THEN** nothing is said of it

### Requirement: The warning leaves out what is done
When the hurricane is warned with the raft tied already (escape-routes "Tying the raft down"), what the player says SHALL send them to a roof and not to the raft, in three ways, in Spanish and in English. When the raft is tied while the warning still waits behind another line of theirs, it SHALL be changed for one of these, or go unsaid if they are under cover too. Solo, offline, the same.

#### Scenario: Solo, tied before it is read
- **GIVEN** exactly one player, offline, on the storm cay, whose warning waits behind another bubble
- **WHEN** they tie the raft and the bubble goes
- **THEN** the warning says that the raft is tied and sends them to a roof

### Requirement: A mend in hand keeps the goal
On an island with nothing left to mend the raft with, the goal SHALL stay on the mend while the raft is under the line its launch is warned at (50) and a mend that is open on her lacks nothing but, at most, the driftwood that lies on every beach, for a launch would undo it. A mend that still waits for what the island does not have (its rope, its cloth) SHALL NOT hold anybody there. Solo, offline, the same.

#### Scenario: Solo, on the last bar
- **GIVEN** exactly one player, offline, on the last bar, with a mend of the raft open and its rope in
- **WHEN** the goal is read
- **THEN** it says to mend the raft, and once the work is done it says to set off
