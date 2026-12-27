## ADDED Requirements

### Requirement: A bubble keeps its side and its shape
A speech bubble SHALL choose its side (over its speaker or under them) and the width of its rows while it opens, in its first quarter of a second, and keep both for as long as it shows. For whatever comes near it later it moves by the pixels it needs on its own side. It SHALL change side only when part of it has been out of the picture or behind a window of the HUD for half a second and all of it can be read on the other side; it is then there at once, and does not cross its speaker. The rule holds for exactly 1 player, offline, and each peer decides it for its own screen.

#### Scenario: Solo at sea, the crossing's line comes and goes
- **GIVEN** a solo rider, offline, whose line hangs under them because the crossing's bar and its line are over the raft
- **WHEN** the crossing's line goes, and another comes
- **THEN** the bubble stays under the rider in the same rows until it ends

#### Scenario: Solo walks out of the picture's reach
- **GIVEN** a solo player whose bubble is over them
- **WHEN** they walk to where its rows are cut by the picture's top for longer than half a second
- **THEN** the bubble is under them from one frame to the next, and stays there

### Requirement: Thoughts wait while something hunts
What a player thinks aloud in their turn (the weather, the island, the smell of the red tide, what a cave looks like) SHALL wait while something hunts them: an animal within 7 tiles that chases, circles, stalks, strikes, rises off its nest or stands at bay, the crabs of a raid that is out or guards who search or chase, wherever these are on their island, or a shark that was called at sea. Whoever has the news keeps it until the hunt is over: what is no longer so by then is not said, and which way a thing lies is worked out as it is said. What waited behind another line as the hunt began waits 15 s at most and is then not said; a talk opened meanwhile holds it back as well (ui-shell "Your own head waits its turn"). A line already up stays, and what is held back does not follow a player who leaves the island. What answers a deed or warns of a danger does not wait: the dangers of ui-shell "A danger does not wait for a talk" (the king tide, the way out of a flooding cave, the last tide, the hurricane's warning and its start, a hat that a squall takes within 15 s), that the hat is gone, and what a squall is good for while the guards are ashore. These are said in their turn, after the line that is up, but for the way out of a flooding cave, which is said at once, over it; and no hunt holds any of them back; that the hurricane has passed is a thought. With exactly 1 player, offline, the same.

#### Scenario: Solo, a dog in the way of a thought
- **GIVEN** a solo player, offline, chased by a wild dog
- **WHEN** they would remark on the island's sandbanks
- **THEN** nothing is said until the dog has let go, and then it is

#### Scenario: Solo, a squall that has come in meanwhile
- **GIVEN** a solo player, offline, with guards after them as the air turns heavy
- **WHEN** the guards give up once the squall is here
- **THEN** nobody says that it will rain

#### Scenario: Solo, the sea comes for the sand
- **GIVEN** a solo player, offline, on the sandbar of a king-tide run, a patrol searching the island
- **WHEN** it is 45 s to the king tide
- **THEN** they say so with the patrol there

#### Scenario: Solo, the hat
- **GIVEN** a solo player, offline, with a hat on, a squall warned and a wild dog after them
- **WHEN** the squall is 15 s away
- **THEN** they say that the wind will take it, dog or no dog

#### Scenario: Solo, a talk opened before the hunt is over
- **GIVEN** a solo player, offline, whose thought waits for the guards who search the island
- **WHEN** they open a talk with somebody and the guards give up
- **THEN** the thought is not said over the talk, and is said once the talk is closed, if it is still so

#### Scenario: Solo, the storm comes in on a hunt
- **GIVEN** a solo player, offline, on the hurricane's key with a wild dog after them
- **WHEN** the storm comes in
- **THEN** they say so with the dog there, once what they were saying has been read

### Requirement: What hunts is seen through a bubble
A speech bubble that lies over an animal in a hunt, a guard, or a shark on its pass at sea SHALL be drawn see-through enough to see them, going there and back in steps, and stay readable; at night no more than leaves what is behind it as dark as the night beside it. The marks of "Speech bubbles keep clear of the marks beside them" and the bubble's place do not change by it. With exactly 1 player, offline, the same.

#### Scenario: Solo, the dog behind the words
- **GIVEN** a solo player, offline, whose bubble is on show
- **WHEN** a wild dog that chases them goes behind it
- **THEN** within 0.15 s the dog can be seen through the plate, and the plate is whole again after it has left

### Requirement: The night opens where the bubble is drawn
The part of the night's dark that a speech bubble leaves clear SHALL be where the bubble is drawn in that frame, also while it walks to its place, so no dark lies on its words and no lit hole beside it. With exactly 1 player, offline, the same.

#### Scenario: Solo, a prompt comes under a line at night
- **GIVEN** a solo player, offline, at night with a line over their head
- **WHEN** a prompt comes and the bubble goes up to make room
- **THEN** in every frame of its way the clear part of the dark is under the plate

## MODIFIED Requirements

### Requirement: Speech bubbles keep clear of each other
A speech bubble that would cover an older one on screen SHALL move straight up until it is 2 px clear of every older bubble it covered; the older bubble keeps its place over its speaker, except a teammate's thought, which gives way to the local player's own line when that one has no other place to be read whole (ui-shell "A player's own words come first"). When up there it would lie under a HUD window or past the picture's top as it opens, it SHALL stand on its speaker's other side instead, clear of the older bubbles (under the speaker, below those that hang there) and by the rule of the HUD's windows; with no room there either it stays where it moved to (from then on "A bubble keeps its side and its shape" decides), and a teammate's is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Bubbles that do not touch do not move. The marks a player's notes draw over animals SHALL go under every bubble. This holds for players', signs' and the coast guard's lines alike. With exactly 1 player, offline, the player's own lines keep clear of the coast guard's.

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
A speech bubble whose plate would lie under a HUD window or past the picture's side or top SHALL move sideways by the least that clears both, its tail still over the speaker and at least 6 px from the plate's side. When no such place is that near while it opens, the plate SHALL hang under the speaker by the same rule, tail up, clear of the interact prompt as well (right below it, where the prompt hangs there too), and stay there while there is room; with none there either its words take wider rows (up to 256 px) and it tries both places again, keeping those rows while it shows; and only when that fails too it stays as it was, centred over the speaker, or, when it is a teammate's, is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Side and rows are chosen while it opens; from then on "A bubble keeps its side and its shape" decides. Each peer does this for its own screen. The rule holds for exactly 1 player.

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

### Requirement: Speech bubbles keep clear of what is open over the run
While a window is open over the run on a peer's screen (the crafting list and its note, a trade, a set piece, the raft's locker, a sign's paper), a speech bubble SHALL keep clear of it on that screen by the same rule as of the HUD's windows. When the window closes, the bubble SHALL be centred again on the side it has. The rule holds for exactly 1 player, offline.

#### Scenario: Solo line at the bench
- **GIVEN** a 1-player run, offline, the crafting list open and a paper right over the player's head
- **WHEN** they say a line of three rows
- **THEN** the plate touches neither the list nor its note, and its tail is over the player
- **AND** when the list closes the plate is centred on the player again, on the side it took

#### Scenario: Nothing open
- **GIVEN** a 1-player run with no window open
- **WHEN** the player says a line
- **THEN** it keeps clear of the HUD's windows alone, as before
