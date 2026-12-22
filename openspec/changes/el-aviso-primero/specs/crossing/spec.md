## ADDED Requirements

### Requirement: A danger's call comes first
On the crossing HUD's line row a danger that was called and has not landed SHALL come before every other line but the break of the raft and its floating again: before the crossing's opening pages, the cutter's loudhailer and how its pass ended, the held or swept word of a swell, a sargassum mat, a lookout's early call and the news. The dangers are a squall's near call, a fin or the boss's, a swell, a waterspout, a leak as it opens, and the cutter's light and its sighting. The newest call has the row for the line's time (3 s, data); past it, the called danger that lands soonest has it. The squall's near call SHALL stay until the reader is tied down or it hits, a swell's until the reader holds on or is tied or it lands, a fin's until it is shooed or strikes; a reader with no vessel afloat to tie to reads those of the squall and the swell once. A squall's far call (30 s ahead) asks nothing yet: it comes after the dangers and before the rest. A squall that hits sooner than its near call's lead is called as the crossing starts. The opening pages SHALL wait while a danger has the row and then show for their whole time. Each peer reads its own row from what it already has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, still loose
- **GIVEN** a 1-player raft crossing whose squall hits at 20 s
- **WHEN** 17 s have passed and the player is not tied
- **THEN** "¡Amárrate, que ahí viene!" still shows, and it leaves as soon as they tie down

#### Scenario: Solo, launched under a squall in the Gulf Stream
- **GIVEN** a 1-player raft crossing in the Gulf Stream whose squall hits at 10 s
- **WHEN** the crossing starts
- **THEN** "¡Amárrate, que ahí viene!" shows from the start, and the Stream's opening shows after the squall for its 6 s

#### Scenario: Solo, a fin while a mat floats by
- **GIVEN** a 1-player raft crossing with a sargassum mat at 20 s and a shark pass at 22 s
- **WHEN** the crossing reaches 17 s
- **THEN** the fin's line has the row and keeps it until the fin is shooed or strikes

#### Scenario: Four riders, one tied
- **GIVEN** four riders on a raft, 5 s before a squall, one of them tied down
- **WHEN** each reads their own row
- **THEN** the loose ones read "¡Amárrate, que ahí viene!" and the tied one does not

## MODIFIED Requirements

### Requirement: Crossing HUD and telegraphs
Each peer in a crossing SHALL draw, top-centre below the day phase and clear of the sign note's place, a progress strip from the departure island to the next (the vessel at the elapsed share) and the vessel's integrity out of its maximum. Short lines show: 30 s and 10 s before a squall hit, when a fin appears (naming its side and what to do), and when a leak opens; which of them has the row is "A danger's call comes first". Hazards, flotsam, leaks and fins are drawn where the host's state puts them. Drawing never changes the crossing. A solo player sees the same.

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
