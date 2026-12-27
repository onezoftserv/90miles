## MODIFIED Requirements

### Requirement: Speech bubbles keep clear of each other
A speech bubble that would cover an older one on screen SHALL move straight up until it is 2 px clear of every older bubble it covered; the older bubble keeps its place over its speaker, except a teammate's thought, which gives way to the local player's own line when that one has no other place to be read whole (ui-shell "A player's own words come first"). When up there it would lie under a HUD window or past the picture's top, it SHALL stand on its speaker's other side instead, clear of the older bubbles (under the speaker, below those that hang there) and by the rule of the HUD's windows; with no room there either it stays where it moved to, and a teammate's is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Bubbles that do not touch do not move. The marks a player's notes draw over animals SHALL go under every bubble. This holds for players', signs' and the coast guard's lines alike. With exactly 1 player, offline, the player's own lines keep clear of the coast guard's.

#### Scenario: The thought and the loudhailer
- **GIVEN** a solo run, offline, with exactly 1 player, swimming beside the patrol boat while it calls out
- **WHEN** the player's own line shows over them
- **THEN** it sits above the loudhailer's line and both can be read

#### Scenario: Two at once at sea
- **GIVEN** a 1-player run at sea with the crossing's strip right over the raft and a second speaker beside the player
- **WHEN** the second speaker says a line and the player another while it shows
- **THEN** both plates are clear of every HUD window and of each other: the first over its speaker, the player's under them
- **AND** it stays there when the first line ends

#### Scenario: A watched animal beside a speaker
- **GIVEN** a 1-player run, a pencil line filling over an animal
- **WHEN** a bubble covers the same place
- **THEN** the words are drawn over the pencil line

### Requirement: Speech bubbles keep clear of the HUD's windows
A speech bubble whose plate would lie under a HUD window or past the picture's side or top SHALL move sideways by the least that clears both, its tail still over the speaker and at least 6 px from the plate's side. When no such place is that near, the plate SHALL hang under the speaker by the same rule, tail up, clear of the interact prompt as well (right below it, where the prompt hangs there too), and stay there while there is room; with none there either its words take wider rows (up to 256 px) and it tries both places again, keeping those rows while it shows; and only when that fails too it stays as it was, centred over the speaker, or, when it is a teammate's, is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Each peer does this for its own screen. The rule holds for exactly 1 player.

#### Scenario: Solo line beside the meters
- **GIVEN** a 1-player run, the player standing still 30 px right of the meters' window at its height
- **WHEN** they say a line whose plate is 166 px wide
- **THEN** the plate touches no HUD window and its tail is over the player

#### Scenario: Solo line with room
- **GIVEN** a 1-player run, the player in the middle of the picture
- **WHEN** they say a line
- **THEN** the plate is centred over them

#### Scenario: Solo line at sea
- **GIVEN** a 1-player run, the player on the raft with the crossing's bar right over them
- **WHEN** they say a line that would lie behind the bar
- **THEN** the plate hangs under them and stays there when the bar goes

#### Scenario: Solo long line at sea with a note open
- **GIVEN** a 1-player run at sea, a two-row line under the crossing's strip and the libreta's card under the raft
- **WHEN** they say a line of five rows
- **THEN** it is said in three wider rows, clear of both, and they do not change until it ends

#### Scenario: Solo line and the prompt under a rider
- **GIVEN** a 1-player run at sea, a prompt under the rider
- **WHEN** they say a line that has no room over them
- **THEN** the plate starts right below the prompt
