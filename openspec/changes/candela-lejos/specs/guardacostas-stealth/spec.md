## ADDED Requirements

### Requirement: The guard drawn by your own fire
When a patrol boat lands its squad for smoke or a noise the players made and had nobody in sight, the guard SHALL look there and not at the sea: from the dock until the dinghy is back aboard, no boat of the island sees a launch at a point more than 12 tiles (data on the patrol boat; 0 turns it off) from where that smoke or noise was, by day or by night, whatever "Launch in view" says. A launch within that distance is seen as that rule says. It SHALL end at once when a soldier, the boat's light or another boat spots a player. A squad out for any other cause (a spot, a seen launch, the crew's alarm, a sweep, a flare) hides no launch. Every peer judges by the boat's synced state, so the launch prompt, the objective row, lying down until dark and the stay clock agree with the host. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie mira el mar.», or for a noise «La guardia viene a ver qué fue esa bulla. Mientras buscan allá, nadie mira el mar.»), when the squad is back aboard («La guardia volvió a la lancha: ya miran el mar otra vez.») and when a sighting ended it («Ya vieron gente: la lancha vuelve a mirar el mar.»); with a built raft within the distance they read «La guardia viene a registrar, y desde ahí se ve la balsa. Más lejos, no la mirarían.» instead. The soldiers ashore see, chase and capture by their own rules. Solo: the lone player lights the fire, walks back and launches by the same rule.

#### Scenario: Solo, a fire far from the raft
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather, its patrol boat on its lap, a fire lit by the player near the shore more than 12 tiles from the raft
- **WHEN** the boat sees the smoke and lands its squad
- **THEN** a launch of the raft is not seen, the objective row does not ask to wait for dark, and the player reads that nobody watches the sea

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
- **THEN** their prompt warns of nothing and their notice row reads that nobody watches the sea

## MODIFIED Requirements

### Requirement: The guard busy at someone else's fire
While the squad of a boat that docked for someone else's signal fire (island-generation "Someone else's signal fire": the boat raised its alert for that fire's smoke) is out, from the dock to the moment the dinghy is back aboard (rowing in, searching, rowing out), the guard SHALL watch the point and not the sea: no boat of the island sees a launch at a point more than 12 tiles (data) from the fire, by day or by night, whatever "Launch in view" says. A launch within 12 tiles of the fire is seen as that rule says. It holds whether the fire still burns or not once the boat has docked for it, and ends with the squad back aboard; a squad out for any other cause opens no window by this rule ("The guard drawn by your own fire" has its own for the players' smoke and noise). The launch prompt's warning, the objective row and the stay clock read the same rule. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie mira el mar.») and when it ends («La guardia volvió a la lancha: ya miran el mar otra vez.»). The soldiers ashore are not blinded: they see, chase and capture by their own rules, and the boat's own light and water rule are as they were. A fire still burning when the squad has gone is smoke again on the boat's next lap, as any fire is, and a new dock for it opens a new window. Solo: the lone player launches alone in the window by the same rule.

#### Scenario: Solo launch while they search the point
- **GIVEN** a 1-player run, offline, on the coast cay at 14:00 in calm weather, a built raft 40 tiles from the signal fire, and a patrol boat docked for the fire with its squad ashore
- **WHEN** the player asks to launch the raft
- **THEN** the launch is not seen and the raft route starts

#### Scenario: Too near the fire
- **GIVEN** the same run with the raft 8 tiles from the fire
- **WHEN** the player asks to launch
- **THEN** the launch is seen as "Launch in view" says

#### Scenario: The squad back aboard
- **GIVEN** the same run after the squad's dinghy is back aboard the boat
- **WHEN** the player asks to launch at 14:00
- **THEN** the launch is seen, and the player has read that the guard watches the sea again

#### Scenario: Another cause opens nothing
- **GIVEN** the same island with the signal fire burning and a boat docked for a launch it saw
- **WHEN** the player asks to launch 40 tiles from the signal fire
- **THEN** the launch is seen
