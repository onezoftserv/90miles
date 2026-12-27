## MODIFIED Requirements

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it, 1.5 s when the raft's lamp has) until it lands or it would no longer hit: "¡Piedra al frente! ¡Vete pa' la derecha y rema!" ("Rock ahead! Go to the right side and paddle!"), and "¡Palos al frente!" for debris, naming the side to go to for the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. The side named SHALL stay the one named, unless it no longer fits inside those limits or the other way has become shorter by 2 tiles. It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time; its other ways are a joke with no lesson. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock a tile west
- **GIVEN** one offline rider on a raft with a rock one tile west of its course at 20 s
- **WHEN** the crossing reaches 15 s
- **THEN** the row reads "¡Piedra al frente! ¡Vete pa' la derecha y rema!", and it leaves once the raft is far enough east that the current will not bring it back in time

#### Scenario: Solo, drifting back over the middle
- **GIVEN** one offline rider told to go right round a rock dead ahead
- **WHEN** they let go of the paddle and the current takes the raft a little left of the rock's middle
- **THEN** the row still says right

#### Scenario: Solo, it goes by
- **GIVEN** one offline rider and a rock that passes a tile clear of the raft
- **WHEN** it crosses the sea
- **THEN** the row says nothing of it

#### Scenario: The reef line
- **GIVEN** two rocks at the same time, one just east of the course and one farther west
- **WHEN** they are called
- **THEN** the way named clears both

#### Scenario: Solo, it hit
- **GIVEN** one offline rider who did not paddle
- **WHEN** the rock lands
- **THEN** the row says a rock hit and that the next one is dodged by paddling

### Requirement: A danger's call comes first
On the crossing HUD's line row a danger that was called and has not landed SHALL come before every other line but the break of the raft and its floating again, and but the reader's own strength when it is the more pressing ("Drowning is named in time"): that they are drowning, and, with a deck to climb, that they are about to, come before all of them, but for whoever carries the wood that floats the raft again. The dangers come before the crossing's opening pages, the cutter's loudhailer and how its pass ended, the held or swept word of a swell, a sargassum mat, a lookout's early call and the news. They are a squall's near call, a fin or the boss's, a swell, a waterspout, a leak as it opens, the strength that runs out of a swimmer with no deck left, and the cutter's light and its sighting. The newest call has the row for the line's time (3 s, data); past it, the called danger that lands soonest has it. The squall's near call SHALL stay until the reader is tied down or it hits, a swell's until it lands (a reader who holds on or is tied reads the wording for that, "Golpe de mar"), a fin's until it is shooed or strikes; a reader in the water, or on a vessel no squall throws riders from, reads the squall's once, and one in the water is called no swell ("A call its reader can obey"). Right after the dangers, and before one already told that is still far, comes the call that somebody out there needs help ("Who needs help is told until it is read"). A squall's far call (30 s ahead) asks nothing yet: it comes after the opening pages and the cutter's words, and waits for them ("A squall that is far waits its turn"). A squall that hits sooner than its near call's lead is called as the crossing starts. The opening pages SHALL wait while a danger, or that call for help, has the row and then show for their whole time, a page cut short from its beginning; a page that had been up for 2.5 s (data) counts as read and does not come back. Each peer reads its own row from what it already has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, still loose
- **GIVEN** a 1-player raft crossing whose squall hits at 20 s
- **WHEN** 17 s have passed and the player is not tied
- **THEN** "¡Amárrate, que ahí viene!" still shows, and it leaves as soon as they tie down

#### Scenario: Solo, launched under a squall in the Gulf Stream
- **GIVEN** a 1-player raft crossing in the Gulf Stream whose squall hits at 10 s
- **WHEN** the crossing starts, and they tie down before it hits
- **THEN** "¡Amárrate, que ahí viene!" shows from the start, and the Stream's opening shows after the squall for its 6 s

#### Scenario: Solo, a fin while a mat floats by
- **GIVEN** a 1-player raft crossing with a sargassum mat at 20 s and a shark pass at 22 s
- **WHEN** the crossing reaches 17 s
- **THEN** the fin's line has the row and keeps it until the fin is shooed or strikes

#### Scenario: Solo, a fin and no strength
- **GIVEN** a lone rider in the water beside their raft with a shark's pass called and 7 s of strength left
- **WHEN** the row is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", which answers the fin too

#### Scenario: Four riders, one tied
- **GIVEN** four riders on a raft, 5 s before a squall, one of them tied down
- **WHEN** each reads their own row
- **THEN** the loose ones read "¡Amárrate, que ahí viene!" and the tied one does not

### Requirement: How an encounter ended waits its turn
While the crossing's line row says something else, the words for how an encounter ended (taken, or left behind) SHALL keep, up to 45 s (la-ultima-lectura: news of somebody is as true half a minute later), and then be shown for the encounter's own line time, from its beginning if it was cut short; words that had been up for 2.5 s (data) count as read and do not come back. A danger called, how a swell went, the ropes' part of a hit, the opening pages, the cutter's words, a squall still far, the lights that get no closer and the fisherman's lines go first; a sargassum mat and the rest of the news wait for these words. Shown once, they are done. A rider who joins later SHALL not read them. With exactly 1 player, offline, the same holds.

#### Scenario: Solo loses the castaway as a rock hits
- **GIVEN** one offline player on a raft crossing whose castaway has just drifted past untaken
- **WHEN** the row says for 6 s that the raft was struck
- **THEN** the row then says that the castaway fell behind, for its usual time, and once only

### Requirement: What a crossing says every time, in other words
The cutter that closes the coast SHALL have at least 27 hails for its sweep. These lines of a crossing SHALL have at least three ways each, in Spanish and in English: the cutter's warning in clear air, the Gulf Stream's line, a squall still far, the paddle, the watch at the bow, the hand line and the ropes named to free hands, a rock that hit, the course taken up again, and a swell being held through, held and lost; those a run shows several times (a rock that hit, the Gulf Stream's line, the watch at the bow, a swell held through and held) SHALL have at least six. The Straits' opening SHALL have at least three ways of its pages, and as many as they read when the fisherman is coming; both pages shown are of one way. The texts other requirements quote for these are the first ways.

Each player's own game SHALL show the first way they have not read, in this run or an earlier one of their profile, the first way before the others, and once all were read the one read longest ago. A way stays the same while it shows. When the same thing happens again on one crossing (another rock, another swell, the course lost and taken up again), it SHALL be told in the next way and not in the words of the time before.

Every way SHALL give the same instruction as the first where the first gives one, and fit the row's two lines; only a rock that hit teaches in its first way alone. What is ahead and from which side it comes keeps one wording. Words only: nothing is sent and the crossing does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three crossings
- **GIVEN** exactly one player, offline, on a new profile
- **WHEN** three crossings open in clear air with the cutter's warning
- **THEN** the first is warned as always, and the second and the third in two other ways, each of which says to tie down or paddle out of the light

#### Scenario: Solo, the second rock
- **GIVEN** exactly one player, offline, on whose raft a rock has just hit
- **WHEN** a second rock hits on the same crossing
- **THEN** the row says it in other words than the first time

#### Scenario: Solo, the last stretch
- **GIVEN** exactly one player, offline, on their second run to the Straits
- **WHEN** the crossing opens
- **THEN** its two pages are the two pages of one way they have not read
