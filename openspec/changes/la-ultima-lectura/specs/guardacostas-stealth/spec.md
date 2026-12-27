## ADDED Requirements

### Requirement: The station's bag goes on from its bread
The notices of what the station gave ("The station's kitchen, in other words") follow one another. Every line said before the bag's, to the party or to a player who was taken alone, SHALL name the sugar water, and the bag's first way SHALL call its two milordos "la misma agua con azúcar, pero con título" ("the same sugar water with a title") and not explain a milordo as if nobody had been given one. The same with exactly 1 player.

#### Scenario: Solo, back from the station for the first time
- **GIVEN** exactly one player, offline, whose profile has read none of these lines
- **WHEN** they are set down on the shore after a capture
- **THEN** the first notice tells of sugar water and bread, and the second of a bag with a compote and two milordos, "la misma agua con azúcar, pero con título"

### Requirement: The promise is that nobody sees you set off
A text that tells the player that the guard is busy ashore SHALL promise only what the rule gives, that no boat of the cay sees them set off, and never that nobody watches the sea: the cutter farther out is another boat and is there on some crossings whatever the guard of the cay is doing. It holds for the notice of the party's own smoke and noise, of somebody else's signal fire, and for the objective row that suggests a fire as a lure. Solo the same.

#### Scenario: Solo, a lure and then the cutter
- **GIVEN** exactly one player, offline, whose fire brought the squad ashore far from the raft
- **WHEN** they read the notice, set off, and meet the cutter on the crossing
- **THEN** the notice said that nobody would see them set off, and no text had said that the sea was unwatched

### Requirement: A boat that goes back to port does not go on with its round
A patrol boat that leaves its round for port, for the weather, SHALL say none of the lines of a quiet pass on the way: the weather's own line says that it has gone. Its other calls are as they were. The same with exactly 1 player, offline.

#### Scenario: Solo, a squall on its way
- **GIVEN** exactly one player, offline, with a boat in the middle of a quiet pass
- **WHEN** a squall sends it to port
- **THEN** its loudspeaker says nothing more until it is back on its round

## MODIFIED Requirements

### Requirement: The guard drawn by your own fire
When a patrol boat lands its squad for smoke or a noise the players made and had nobody in sight, the guard SHALL look there and not at the sea: from the dock until the dinghy is back aboard, no boat of the island sees a launch at a point more than 12 tiles (data on the patrol boat; 0 turns it off) from where that smoke or noise was, by day or by night, whatever "Launch in view" says. A launch within that distance is seen as that rule says. It SHALL end at once when a soldier, the boat's light or another boat spots a player. A squad out for any other cause (a spot, a seen launch, the crew's alarm, a sweep, a flare) hides no launch. Every peer judges by the boat's synced state, so the launch prompt, the objective row, lying down until dark and the stay clock agree with the host. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie te ve zarpar.», or for a noise «La guardia viene a ver qué fue esa bulla. Mientras buscan allá, nadie te ve zarpar.»), when the squad is back aboard («En la lancha ya miran el mar otra vez: se acabó la distracción.») and when a sighting ended it («Ya vieron gente: la lancha vuelve a mirar el mar.»), but none of these in a squall or in fog ("Nobody watches the sea in a squall or in fog"); with a built raft within the distance they read «La guardia viene a registrar, y desde ahí ve la balsa. La próxima vez, llámala más lejos.» instead. The soldiers ashore see, chase and capture by their own rules. Solo: the lone player lights the fire, walks back and launches by the same rule.

#### Scenario: Solo, a fire far from the raft
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather, its patrol boat on its lap, a fire lit by the player near the shore more than 12 tiles from the raft
- **WHEN** the boat sees the smoke and lands its squad
- **THEN** a launch of the raft is not seen, the objective row does not ask to wait for dark, and the player reads that nobody sees them set off

#### Scenario: Solo, a fire by the raft
- **GIVEN** the same run with the fire within 12 tiles of the raft
- **WHEN** the squad lands for it
- **THEN** a launch of the raft is seen as "Launch in view" says

#### Scenario: Solo, spotted
- **GIVEN** the first run with the squad ashore for the fire
- **WHEN** a soldier spots the player
- **THEN** a launch is seen again, and the player reads why

#### Scenario: The squad back aboard
- **GIVEN** the first run, nobody spotted
- **WHEN** the dinghy is back aboard the boat
- **THEN** a launch is seen again, and the player reads that the guard watches the sea

#### Scenario: On a client
- **GIVEN** a host and a client on the island, and a squad ashore for a fire the client's player lit far from the raft
- **WHEN** the client's player stands at the raft
- **THEN** their prompt warns of nothing and their notice row reads that nobody sees them set off
