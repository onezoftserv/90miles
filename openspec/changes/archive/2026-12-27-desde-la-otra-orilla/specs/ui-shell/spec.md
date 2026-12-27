## MODIFIED Requirements

### Requirement: Ánima keys
While the local player is dead, or waits alive on the next shore, and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, each drawn as a key cap, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. For one who waits alive the line SHALL begin with "Desde allá:" and not name an ánima, with no line about coming back and no crab; one the coast guard rowed away has no such keys. The hint line, and the line over it that says whether they come back, SHALL stand together in one window as wide as the longer of them, apart from the watching line, inside the screen in both languages, and marks of the world keep off it. Solo: the HUD has no ánima keys, hint or cursor.

#### Scenario: Dead and watching
- **GIVEN** a co-op player whose body died and who watches a teammate
- **WHEN** they press interact
- **THEN** one ask to point is sent, at a spot within reach of the watched teammate

#### Scenario: Alive, or solo
- **GIVEN** a living co-op player, or a solo player
- **WHEN** they press interact
- **THEN** no ask is sent and no hint line shows

#### Scenario: Read over the surf
- **GIVEN** a dead co-op player who watches a friend on a beach, in Spanish or in English
- **WHEN** the two lines show
- **THEN** both stand in one window that does not touch the watching line, and each key is a key cap

#### Scenario: Waiting on the next shore
- **GIVEN** a co-op player alive on the next shore who watches the friend still on the island
- **WHEN** the HUD draws
- **THEN** one line reads "Desde allá:" with the three keys, and the attack key turns them into nothing

### Requirement: Ánima marks
Every peer SHALL draw what the host says an ánima did, in the world, faint and brief: a pale ring where they pointed, pale streaks blowing across the spot of a warning from the threat's side with a quiet cue, and a small puff where a nudged item came to rest. Each has a dark edge, so that it shows on sand. Each fades and is gone within the mark's time (data). The marks are drawing only.

#### Scenario: A mark fades
- **GIVEN** a mark just shown
- **WHEN** half its time passes, then the rest
- **THEN** it is fainter, then gone

### Requirement: Objective at launch and at sea
While the local player, alive, has left the island on a crossing, the objective row SHALL read "Aguanta hasta tierra" ("Make it to land"), or, while a friend lies on the ground out there, what they need ("A friend down across the sea"), and once they are across on their feet and wait for the rest, who is still on the way ("En la orilla. Esperando a: chela"). Whoever died reads what "What whoever died reads" gives them. Otherwise, while the island's built raft stands under the line its launch is warned at (50), it reads "Remienda la balsa: 18/100" ("Mend the raft: 18/100") with the raft's integrity and maximum, by day and by night, unless the raft is too worn to be let go (under 30) and another way off is ready, which is then the goal ("The goal follows another way off"). One at 30 or more, which may leave, is told so only where it can be mended: on an island that keeps a rope only for a raft too worn to leave (`ChainData.loose_raft_kit`, the last bar), and while neither the player nor a mate standing there carries a rope, or the cloth that braids one (or that a mechanic caulks with), and no mend that lacks at most its driftwood is open on her ("A mend in hand keeps the goal"), the row goes on to the lines after it. Otherwise, while the island's raft is built and the launch would not wait for the dark ("Objective waits for the dark"), it reads the island's launch line (content-data "Launch lines"), or the default "Zarpa pa'l norte" ("Set off north"). With exactly 1 player, offline, the lines are the same.

#### Scenario: Built, then at sea
- **GIVEN** a solo player, offline, on the sandbar at night with the raft built
- **WHEN** the HUD is drawn, and again after they launch
- **THEN** the row reads "Zarpa pa'l próximo cayo", then "Aguanta hasta tierra" for the whole crossing

#### Scenario: The coast cay uses the default line
- **GIVEN** a solo player, offline, who reached the coast cay with an intact raft, at night
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Zarpa pa'l norte"

#### Scenario: Solo lands with a broken raft
- **GIVEN** a solo player, offline, on an island by day whose beached raft is at 18 of 100
- **WHEN** the HUD is drawn, and again with the raft mended to 53
- **THEN** the row reads "Remienda la balsa: 18/100", then "Espera la noche pa' zarpar" while a patrol boat would see the launch

#### Scenario: The last bar has no rope for a raft that may leave
- **GIVEN** a solo player, offline, on the last bar at night with an empty bag and a raft at 40 of 100
- **WHEN** the HUD is drawn, and again with a rope in the bag
- **THEN** the row reads the launch line, then "Remienda la balsa: 40/100"

#### Scenario: Across before the rest
- **GIVEN** Yuni across and alive on the next shore, and chela still on the island
- **WHEN** Yuni's row draws
- **THEN** it reads "En la orilla. Esperando a: chela", and nothing else on the screen says it again

#### Scenario: Solo, nobody to wait for
- **GIVEN** one offline player whose crossing ended
- **WHEN** the row draws before the next island is up
- **THEN** it names nobody
