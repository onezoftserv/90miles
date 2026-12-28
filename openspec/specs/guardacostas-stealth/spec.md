# guardacostas-stealth

## Purpose
The human threat: patrol boats, searchlights, shore squads and capture. Plus the player stealth model. Study: Brogue's stealth range and noise (`Monsters.c`, `playerMoves`), DCSS stealth skill.

## Requirements

### Requirement: Patrol route
Each patrol boat SHALL circle its island once per loop, through deep water 4 tiles outside the island's convex hull. A loop lasts 180 s plus 10 s per Experiencia level: 20 s on the horizon, then a 100 s lap in sight that starts and ends at the hull's east (windward) end, then out of sight. While the weather keeps patrols in port no boat is in sight. (Changes docs/BESTIARY.md "Guardacostas patrol boat".)

#### Scenario: Patrol on the horizon
- **GIVEN** a coast-chain island with one patrol boat
- **WHEN** the boat is 20 s from starting its lap
- **THEN** it is on the horizon, not in sight and with no light; its lap starts 20 s later at the east end and ends there 100 s after that; and the next horizon warning comes 180 s after the first

#### Scenario: One lap round the island
- **GIVEN** a solo player on the sandbar with its one boat
- **WHEN** a whole lap runs
- **THEN** the boat stayed on deep water at least 4 tiles outside the island's convex hull, went once round the island and ended at the east end where it started

#### Scenario: A squall keeps the patrol in port
- **GIVEN** a solo player on the coast cay and a boat in sight halfway through its lap
- **WHEN** a squall starts
- **THEN** the boat leaves sight at once with its light off, and no boat comes into sight until the squall has ended and a new 20 s horizon warning has run

#### Scenario: Experiencia lengthens the loop
- **GIVEN** a run at Experiencia level 2
- **WHEN** a boat's loop runs
- **THEN** the loop lasts 200 s, its horizon warning 20 s and its lap 100 s

### Requirement: Searchlight
At night each patrol boat in sight SHALL project a light cone 60° wide and 10 tiles long, sweeping back and forth at 30°/s over a 120° arc centred on the direction from the boat to the island's centre. Terrain does not block the light. It is off at dawn, by day and at dusk, and in weather that disables sight. A player inside a cone who is not hidden fills their spot meter.

#### Scenario: Caught in the cone
- **GIVEN** night and a patrol's searchlight sweeping the beach
- **WHEN** a player who is not hidden stays inside the 60°, 10-tile cone for 2 s
- **THEN** the player is spotted

#### Scenario: No light by day
- **GIVEN** a solo player standing on open sand by day, out of the water
- **WHEN** a boat in sight passes 4 tiles from them
- **THEN** no cone is drawn and the player's spot meter stays at 0

#### Scenario: The sweep faces the island
- **GIVEN** a boat in sight at night, its alert not running
- **WHEN** its beam is followed for 8 s
- **THEN** the beam's centre stayed within 60° of the direction from the boat to the island's centre, reversed at each end of that arc, and came back to where it started

### Requirement: Hidden states
A player SHALL be hidden from a patrol's sight while crouching on brush, while on mangrove in any posture, while on a roofed cell (a hut or post the island marks) in any posture, while standing in a dug pit (crafting-inventory "The shovel-oar's pit") in any posture, or while diving (at most 5 s). A hidden player's spot meter never fills. In weather that disables sight (fog) no player can be spotted by sight. Each Stealth level adds 1 s to the player's spot time, up to +3.

#### Scenario: Crouching in mangrove
- **GIVEN** a player crouching on a mangrove tile
- **WHEN** a searchlight cone covers them
- **THEN** they are hidden and are not spotted

#### Scenario: Standing in mangrove
- **GIVEN** a player standing upright on a mangrove tile at night
- **WHEN** a searchlight cone covers them for 5 s
- **THEN** they are hidden and are not spotted

#### Scenario: Standing in the hut
- **GIVEN** a solo player standing upright inside the sandbar's hut at night
- **WHEN** a searchlight cone covers them for 5 s
- **THEN** their spot meter stays at 0 and the hidden mark shows over them

#### Scenario: Standing in a pit
- **GIVEN** a solo player standing upright in a pit they dug on open sand
- **WHEN** their movement is stepped on land
- **THEN** they are hidden, and one step out of the pit they are not

#### Scenario: Crouch-walking through scrub
- **GIVEN** a solo player crouch-walking across scrub at night
- **WHEN** a cone covers them for 5 s and they then step onto sand still inside it
- **THEN** their spot meter stayed at 0 on the scrub and starts filling on the sand

#### Scenario: Diving under the light
- **GIVEN** a solo swimmer inside a cone at night with 1 s on their spot meter
- **WHEN** they dive and stay under for 4 s
- **THEN** their meter did not fill while they were under, and fills again once they surface inside the cone

#### Scenario: Fog hides everyone
- **GIVEN** night in weather that disables sight and a solo player standing on open beach
- **WHEN** a boat laps the island
- **THEN** no light is drawn and the player is never spotted

#### Scenario: Stealth adds time
- **GIVEN** a player with Stealth level 2, standing in a lit cone at night
- **WHEN** they stay lit
- **THEN** they are not spotted at 3.5 s and are spotted at 4 s; at Stealth level 5 they would be spotted at 5 s

### Requirement: Triggers
A patrol boat in sight SHALL also be alerted by smoke: a lit fire within 2 tiles of the sea at night that is not on a roofed cell, or any lit fire within 6 tiles of the sea by day (dawn and dusk count as night), once per fire per lap. It SHALL be alerted by noise of radius 8 tiles or more whose source is within that radius of the boat. A swimmer who is not diving and is within 6 tiles of the boat is spotted at once. The sea is deep or shallow water joined to the map edge.

#### Scenario: Fire in the hut
- **GIVEN** a fire inside the ruined hut at night
- **WHEN** the patrol passes
- **THEN** no smoke alert is raised and the party is not spotted

#### Scenario: A beach fire at night
- **GIVEN** a solo player's lit fire 1 tile from the sea at night
- **WHEN** a boat comes into sight
- **THEN** the boat raises one smoke alert at the fire, and no second one for that fire during that lap

#### Scenario: Put out in time
- **GIVEN** a solo player's lit fire 1 tile from the sea at night
- **WHEN** they put it out while the boat is on the horizon
- **THEN** no smoke alert is raised during the lap that follows

#### Scenario: An inland fire at night
- **GIVEN** a lit fire 4 tiles from the sea at night, on open ground
- **WHEN** a boat laps the island
- **THEN** no smoke alert is raised

#### Scenario: A day fire
- **GIVEN** a lit fire 5 tiles from the sea by day
- **WHEN** a boat comes into sight
- **THEN** the boat raises a smoke alert at the fire

#### Scenario: A loud noise near the boat
- **GIVEN** a boat in sight
- **WHEN** a noise of radius 15 tiles is made 12 tiles from it
- **THEN** the boat raises a noise alert at the noise's source

#### Scenario: Noises the boat does not hear
- **GIVEN** a boat in sight
- **WHEN** a noise of radius 15 tiles is made 20 tiles from it, and a noise of radius 6 tiles 3 tiles from it
- **THEN** neither raises an alert

#### Scenario: A swimmer near the boat
- **GIVEN** a solo player swimming 5 tiles from a boat in sight, by day
- **WHEN** the boat checks the water
- **THEN** the player is spotted at once

#### Scenario: A diver near the boat
- **GIVEN** a solo player diving 3 tiles from a boat in sight
- **WHEN** the boat checks the water during the dive
- **THEN** the player is not spotted

### Requirement: Chase and shore squad
When a boat in sight spots a swimmer it SHALL chase them (Boat chase at sea). When it raises an alert whose cause is on land (a player spotted on land, smoke or noise) and no squad is ashore on the island, it SHALL land a 3-soldier squad by dinghy on the nearest beach (on the nearest land when that is more than 6 tiles nearer; none for a sighting or a noise in the first 60 s after a crossing, creatures-ai "Landing grace before a squad"), which searches for 180 s: every lit fire first, then the last known position, then a random walk. Soldiers capture on a 1 s touch within 1 tile and walk captives to the dinghy. One player meets the same three. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: Squad lands
- **GIVEN** the party is spotted while on land
- **WHEN** the boat responds
- **THEN** it lands a 3-soldier squad that searches for 180 s: the fire first, then the last known position, then a random walk

#### Scenario: A solo player on the beach at night
- **GIVEN** a solo player on the sandbar at night, standing on open sand inside a boat's cone
- **WHEN** their spot meter reaches 2 s
- **THEN** the boat stops, its dinghy rows to the beach nearest the boat at 2 tiles/s, and three soldiers step ashore there and start searching

#### Scenario: A day fire brings the squad
- **GIVEN** a solo player's lit fire 5 tiles from the sea by day, with no player spotted
- **WHEN** a boat comes into sight and raises the smoke alert
- **THEN** a squad lands, and the fire is the first point it searches

#### Scenario: One squad at a time
- **GIVEN** a squad ashore on the coast cay
- **WHEN** another alert is raised on land
- **THEN** no second squad lands

### Requirement: Free a captive
A free player who holds interact for 1 s on a captive while no soldier is within 3 tiles of the captive SHALL free them, on the walk or in the squad's dinghy on the landing beach (sneaking aboard). A soldier coming within 3 tiles during the hold cancels it. A swimmer hauled aboard the boat cannot be freed. When no other living player is free (always so in a 1-player run), nobody is left to free the captive: the capture is a whole-party capture and follows Capture outcome at once.

#### Scenario: Unguarded captive
- **GIVEN** a captive with the nearest soldier 4 tiles away
- **WHEN** a teammate holds interact on the captive for 1 s
- **THEN** the captive is freed

#### Scenario: Solo player is never held on the dock
- **GIVEN** a 1-player run whose player is caught by a soldier's 1 s touch
- **WHEN** the capture completes
- **THEN** the player is not held in the dinghy or aboard; `la_captura` plays at once

#### Scenario: Sneaking aboard the dinghy
- **GIVEN** a host and a client, the client's player sitting captive in the dinghy and every soldier more than 3 tiles away
- **WHEN** the host's player holds interact on the captive for 1 s
- **THEN** the captive is freed and stands on the landing beach, on both peers

#### Scenario: The guard comes back
- **GIVEN** a teammate 0.5 s into freeing a captive
- **WHEN** a soldier comes within 3 tiles of the captive
- **THEN** the hold is cancelled and the captive stays a captive

### Requirement: Capture outcome
On a whole-party capture on an island (solo: the only player), `la_captura` SHALL play with Rodríguez. If the persuasion check passes, the party is released at the next island. Otherwise the party restarts the previous island, each player keeping their items except fire sources (items that can light a fire); keepsakes are always kept. Whoever `la_captura` sends back SHALL have been fed at the station: each living player lands there with thirst at least 70 and hunger at least 50, a jabita of 2 milordos and 1 compote (the data of Taken captives) in their bag or, with no room, at their feet, and a line that says so; it is that island's jabita for them. Their energy and health stay as they were. A party released onward, set down where it was caught or sent back by the Americans gets none of this. On an island visit that a whole-party capture began (a restart or a release) and that no crossing has left since, a capture whose check fails does not send the party back again: it follows A second capture on one visit. A whole-party capture during the final crossing follows Capture on the final crossing instead. A captive taken while a player is still free follows Taken captives. In every outcome but Marisol's Rodríguez says that he is off to port ("The act before the goodbye" says when), and The patrol stands off after a capture follows them all. (Changes docs/GAME_DESIGN.md §9.)

#### Scenario: Persuasion succeeds
- **GIVEN** every player is captured, and a captured Médico has morale 65
- **WHEN** the `la_captura` scene plays with Rodríguez
- **THEN** the party is released at the next island

#### Scenario: Solo Médico talks their way out
- **GIVEN** a 1-player run on the sandbar whose only player is a Médico with morale 65
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check passes and the player is released on the coast cay

#### Scenario: Solo capture fails
- **GIVEN** a 1-player run on island 3 whose only player is a Pescador with morale 40, carrying a knife, 3 rope, a lighter and the Foto de la familia keepsake
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check fails (morale 40 < 60, no Maestro or Médico), and the player restarts island 2 holding the knife, the 3 rope and the Foto, without the lighter

#### Scenario: A final-crossing capture skips the scene
- **GIVEN** a 1-player run whose only player is captured during the final crossing
- **WHEN** the capture is resolved
- **THEN** `la_captura` does not play and no persuasion check is rolled

#### Scenario: A good plea outranks staying
- **GIVEN** a 1-player run restarted on the sandbar by a capture, whose player is now a Médico with morale 65
- **WHEN** a soldier captures the player again on that visit
- **THEN** the check passes and the player is released on the coast cay

#### Scenario: Solo, sent back with something to drink
- **GIVEN** a 1-player run caught on the sandbar with morale 40, thirst 40, hunger 30, energy 18 and a lighter
- **WHEN** `la_captura` sends the player back
- **THEN** they stand on the sandbar's beach with thirst 70, hunger 50, energy as it was, 2 milordos and a compote, without the lighter and with no raft, and they read what the station gave them

#### Scenario: Caught again before a crossing
- **GIVEN** that player, caught again on the same visit with thirst 40 and the check failing
- **WHEN** the scene sets them down on the beach
- **THEN** their thirst is still 40 and they are given no jabita

#### Scenario: A bag with no room
- **GIVEN** a 1-player run whose bag is full
- **WHEN** `la_captura` sends the player back
- **THEN** the 2 milordos and the compote lie at their feet on the island they are sent to

#### Scenario: Each with their own
- **GIVEN** a host and a client caught together on the coast cay
- **WHEN** `la_captura` sends them back to the sandbar
- **THEN** both have drunk, each carries a jabita, both peers are told, and a friend rowed away later on the sandbar is set ashore there with no second one

### Requirement: Fade with distance
A mid-chain island (the mangrove, reef and rocky key families) SHALL get its patrol boats with a 30% chance, rolled once per island from the run seed, and then as many as a coast-chain island gets. A far-chain island (storm key, shipwreck reef) SHALL get none. The final crossing has exactly one patrol, which comes with the final crossing. Chain-specific limits (the mangrove's spit; the lighthouse key, which has no patrol boat, only the launch that passes by at dawn, "The six o'clock launch") come with those chains. One player gets the base count. (Changes docs/ISLANDS.md "Chains and distance": "fewer patrols" is a 30% chance.)

#### Scenario: Far chain
- **GIVEN** a far-chain island
- **WHEN** it is generated
- **THEN** it has no patrols

#### Scenario: Mid chains have fewer patrols
- **GIVEN** a mid-chain island set up for 1 player
- **WHEN** it is set up under 1,000 different run seeds
- **THEN** between 26% and 34% of them have patrol boats, and each of those has one or two

#### Scenario: The same island keeps its patrol
- **GIVEN** a 1-player run whose mid-chain island rolled a patrol
- **WHEN** that island is set up again from the same run seed
- **THEN** it has the same number of boats

### Requirement: Previous island after capture
When a capture sends the party back, the previous island SHALL be regenerated from the run seed and set up again for the living, connected players at that moment (Resource spawns, Escape routes), and the party SHALL restart on its landing beach. On island 1, which has no previous island, the party SHALL restart island 1, regenerated from the run seed the same way, with the same inventory rule (minus fire sources, keepsakes kept). The secret cay (secret-cay) is never the previous island: a party captured on the island it reached after the cay restarts the island it left for the cay. A regenerated island never places a secret piece that somebody in the run has already taken (the run keeps a flag for each as it is taken), so a capture never makes a second map or compass; one that nobody had found lies there again. The same holds with 1 player. (Changes docs/GAME_DESIGN.md §9 "Guardacostas and stealth" for the cay and the pieces.)

#### Scenario: Previous island is fresh
- GIVEN a 1-player run whose player used all the driftwood on island 2 for a raft and was then captured on island 3 with persuasion failing
- WHEN the player restarts island 2
- THEN island 2 has the terrain, POIs and resources it had on first arrival, from the same run seed

#### Scenario: Caught on the sandbar
- GIVEN a 1-player run on island 1 whose player carries a knife, 3 rope, a lighter and the Foto de la familia keepsake, with morale 40
- WHEN a shore squad captures the player and persuasion fails
- THEN island 1 is regenerated from the run seed and the player lands on its beach with the knife, the 3 rope and the Foto, without the lighter

#### Scenario: Caught after the detour
- GIVEN a 1-player run that left island 4 for the secret cay, went on to island 5 and was captured there with persuasion failing
- WHEN the player restarts
- THEN they restart island 4, regenerated from the run seed, not the cay

#### Scenario: A taken piece is not placed again
- **GIVEN** a 1-player run that took the map on island 3 and was captured on island 4 with persuasion failing
- **WHEN** the player restarts island 3, regenerated from the run seed
- **THEN** island 3 holds no map, and the player still carries the one they took

#### Scenario: Solo, a piece nobody had found
- **GIVEN** a 1-player run captured on island 4 that never found the map of island 3
- **WHEN** the player restarts island 3, regenerated from the run seed
- **THEN** the map lies there still

### Requirement: Capture on the final crossing
If every living player is captured during the final crossing, the run SHALL end with the `devuelto` ending (endings-progression) instead of Capture outcome: no persuasion check is rolled and no island is restarted.

#### Scenario: Solo player caught in the Straits
- GIVEN a 1-player run on the final crossing with morale 70 and a Maestro as the only player
- WHEN the final patrol captures the player
- THEN no persuasion check is rolled, the run ends and the `devuelto` ending plays

### Requirement: Spot meter
The host SHALL keep a spot meter in seconds for each living player in the run. It fills 1 s per second while the player is inside any lit cone and not hidden, and drains 0.5 s per second otherwise, never below 0. When it reaches the player's spot time (2 s plus their Stealth bonus), the player is spotted by the boat whose cone lit them and the meter goes back to 0. A player whose background has the Stealth skill (the Ex-militar) stands at the practice tuning's start level for an own skill, 1 level, so their Stealth bonus is 1 s and their spot time 3 s; Stealth does not grow with use. Dead and dropped players have no meter.

#### Scenario: Out of the light in time
- **GIVEN** a solo player lit and not hidden at night
- **WHEN** they leave the cone after 1.5 s
- **THEN** they are not spotted, their meter reads 1.5 s and drains to 0 over the next 3 s

#### Scenario: Two sweeps catch a still player
- **GIVEN** a solo player standing still on open sand at night, lit for 1.5 s and then out of the cone for 1 s
- **WHEN** the cone comes back over them
- **THEN** they are spotted 1 s later, their meter having held 1 s when the cone returned

#### Scenario: The meter follows its player
- **GIVEN** a host and a client, each with a player standing on open sand at night
- **WHEN** only the client's player is lit for 1 s
- **THEN** the client's player's meter reads 1 s and the host's player's meter reads 0

#### Scenario: A solo Ex-militar takes longer to spot
- **GIVEN** one offline Ex-militar lit and not hidden at night
- **WHEN** 2.5 s pass in the light
- **THEN** he is not spotted and his meter stands at five sixths of his 3 s

### Requirement: Patrol count
Each island SHALL get its patrol boats when it is set up: one on the sandbar, one on a coast-chain island plus a 50% chance of a second, and one more per 2 living, connected players, rounded down. The boats on one island share its loop, their loops offset evenly in time. An off-graph island (the secret cay) gets none. One player gets the base count.

#### Scenario: Solo on the sandbar
- **GIVEN** a solo run
- **WHEN** the sandbar is set up
- **THEN** it has exactly one patrol boat

#### Scenario: Four players on the coast cay
- **GIVEN** four living, connected players and a coast cay whose roll gave a second boat
- **WHEN** the coast cay is set up
- **THEN** it has four boats on one loop, each starting its horizon warning 45 s after the one before

#### Scenario: No patrol on the secret cay
- **GIVEN** a solo party arriving at the secret cay
- **WHEN** the cay is set up
- **THEN** it has no patrol boat and nothing is drawn on the horizon

### Requirement: Alert
When a boat spots a player or raises a smoke or noise alert, it SHALL stop and run an alert: its loudhailer calls out what it is answering, unless that was called a moment ago ("The same cause is called once"), in formal Spanish (someone in sight, a swimmer, a launch, smoke, noises, a flare or a search of the shore), and at night its light aims at the cause. A spotted swimmer is chased (Boat chase at sea). An alert whose cause is on land lands the squad when none is ashore, and lasts until the squad is back aboard. Otherwise a spotted player stays locked while visible within 10 tiles, then the light sweeps 30° round the last known position and the alert ends 20 s later unless a new spot restarts it. The boat then resumes its lap where it stopped. One player meets the same alert.

#### Scenario: Solo player spotted, hides and gets away
- **GIVEN** a solo player spotted on the sandbar at night, 3 tiles from a scrub patch
- **WHEN** they crouch on the scrub and crouch-walk through it until they are more than 3 tiles from where they hid
- **THEN** the lock breaks where they hid, the light sweeps round that place, the squad lands and searches it without finding them, and once the squad is back aboard the boat resumes its lap

#### Scenario: Out of range
- **GIVEN** a locked player at night
- **WHEN** they get more than 10 tiles from the boat
- **THEN** the lock breaks and the light sweeps round the last known position

#### Scenario: Spotted again during the search
- **GIVEN** a boat sweeping a last known position 12 s into its search, with no squad of its own ashore
- **WHEN** a player who is not hidden fills their spot meter in its light
- **THEN** that player is locked and the 20 s starts again once the lock breaks

#### Scenario: The lap waits for the alert
- **GIVEN** a boat that stops 30 s into its lap for an alert lasting 25 s
- **WHEN** the alert ends
- **THEN** the boat goes on from the same place, ends its lap 70 s later, and that loop lasted 205 s

#### Scenario: A smoke alert by day
- **GIVEN** a day fire within 6 tiles of the sea and a boat coming into sight
- **WHEN** the boat raises the smoke alert
- **THEN** it stops with no light, its loudhailer calls out, it lands the squad, and it resumes its lap once the squad is back aboard

#### Scenario: The alert is reported
- **GIVEN** a boat in sight
- **WHEN** it spots a player, or raises a smoke or noise alert
- **THEN** the alert is reported once with its cause (sight, water, smoke or noise) and the position it aims at

#### Scenario: A second boat while the squad is ashore
- **GIVEN** a coast cay with two boats, a squad from the first ashore, and the second boat in sight at night
- **WHEN** the second boat spots a player on the beach
- **THEN** it runs the plain alert and lands no squad, and the squad's last known position moves to where that player was spotted

#### Scenario: Solo, the smoke is named
- **GIVEN** a solo player's fire by the shore at night and a boat in sight
- **WHEN** the boat raises the smoke alert
- **THEN** its call window says that smoke was seen on the shore, and when it later sees the player, that they can be seen from the vessel

#### Scenario: The same reason on every peer
- **GIVEN** a host and a client
- **WHEN** the boat spots the client's player
- **THEN** the client's boat carries the same cause and both read the same line

### Requirement: Patrols on every peer
The host SHALL run every patrol boat, spot meter and trigger; a client never decides a spot or a hidden state. Every peer SHALL draw each boat in sight and its cone from the host's loop clock and beam aim, so a client's cone matches the host's to within one sync interval. A client that joins mid-lap SHALL get every boat's clock and aim with the island. One offline player is the host.

#### Scenario: The client's cone matches the host's
- **GIVEN** a host and a client at night with a boat in sight
- **WHEN** the client draws the boat for 5 s
- **THEN** at every sync the client's boat position and beam centre match the host's within one sync interval's movement

#### Scenario: Joining mid-lap
- **GIVEN** a host whose boat is 40 s into its lap at night
- **WHEN** a client joins
- **THEN** the client's first drawn frame shows the boat at the host's place on the loop with its cone at the host's aim

#### Scenario: A client cannot hide by claiming it
- **GIVEN** a client whose player stands on open sand at night inside a lit cone
- **WHEN** the client sends crouch intents while standing on sand
- **THEN** the host still fills that player's meter and spots them at 2 s

### Requirement: Patrol cues
Every peer SHALL show three cues. During each boat's 20 s horizon warning, a 17×10 outlined boat in a small window of its own blinks along the top of the HUD, its bow to the view's middle, clear of the screen's edges and of every top window: a lit hull at night, a grey hull by day. While a player's spot meter is above 0, an 11×7 open-eye mark on a dark plate shows over them, drawn by the HUD like the hidden mark, with a bar under it filling with the meter. When an alert starts and ends, the loudhailer's line, if it calls one ("The same cause is called once"), shows in a call window over the boat, in formal Spanish when the language is Spanish.

#### Scenario: A solo player sees the warning
- **GIVEN** a solo player on the sandbar at night
- **WHEN** the boat starts its horizon warning
- **THEN** a lit boat chip blinks on the HUD horizon band for 20 s and goes when the lap starts

#### Scenario: The chip by day
- **GIVEN** a solo player on the sandbar by day
- **WHEN** the boat starts its horizon warning
- **THEN** the chip is a grey hull 17 px wide and 10 px tall with its outline, and it blinks faster in the last 5 s of the warning

#### Scenario: Solo, between two windows with no room
- **GIVEN** a solo player with the tide's window and the clock's 6 px apart
- **WHEN** the boat's bearing falls on either
- **THEN** its window stands to one side of both and overlaps neither

#### Scenario: The eye opens while lit
- **GIVEN** a host and a client at night
- **WHEN** the client's player has been lit for 1 s
- **THEN** both peers show the plated open eye over that player with its bar half filled, and neither shows it once the meter is back at 0

#### Scenario: A solo player reads the meter
- **GIVEN** a solo player lit by the searchlight
- **WHEN** their spot meter passes three quarters
- **THEN** the bar under their eye is more than three quarters full and has turned to the alarm colour

#### Scenario: The loudhailer speaks
- **GIVEN** a solo player whose language is Spanish
- **WHEN** a boat starts an alert
- **THEN** one of the boat's Spanish alert lines shows in a call window over the boat

### Requirement: Patrol data
Each patrol kind's numbers and lines SHALL be data in its creature file: the loop's period, horizon warning, lap, hull offset and boat counts; the cone's width, length, sweep speed and arc; the spot time, fill and drain; the trigger distances; the alert's length and search sweep; the loudhailer lines in Spanish and English; the phases it is on duty (`active_phases`); its own dice stream (`dice_stream`); and its hull art (`hull_frames`). A patrol with no searchlight phases needs no cone or range. A new patrol kind with the existing behavior needs no script edit.

#### Scenario: Retuned by data
- **GIVEN** a copy of the patrol boat's file with a 45° cone and a 90 s lap
- **WHEN** a solo island is set up with it
- **THEN** its boat sweeps a 45° cone and laps the island in 90 s, with no script changed

#### Scenario: The patrol boat passes the content check
- **GIVEN** the game's content
- **WHEN** the content check runs
- **THEN** the patrol boat's file loads with its patrol part and no problems

#### Scenario: A patrol without a searchlight passes the content check
- **GIVEN** the jet-ski's file, with no searchlight phases and no cone
- **WHEN** the content check runs
- **THEN** it reports no problems

### Requirement: Launch in view
A route marked as seen at launch (the raft) SHALL be seen when it starts while one of the island's patrol boats is out and sight works. In a phase when that boat's searchlight is off (dawn, day, dusk) it always sees it: by day the guard sees the whole sea. In a searchlight phase (night) it sees it only while its light covers the starter. A squall (patrols in port), a weather that blinds sight, or an island with no patrol hides it. Solo the same. (Adds to docs/GAME_DESIGN.md §9.)

#### Scenario: Solo by day
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather, its one patrol boat away beyond the horizon
- **WHEN** the player asks to launch the built raft
- **THEN** the launch is seen

#### Scenario: Solo at night, out of the light
- **GIVEN** a 1-player run, offline, on the sandbar at 22:00 in calm weather, its patrol boat on its lap with the searchlight not on the player
- **WHEN** the player asks to launch the built raft
- **THEN** the launch is not seen and the raft route starts

#### Scenario: Solo at night, in the light
- **GIVEN** the same run at 22:00 with the searchlight's cone on the player at the raft
- **WHEN** the player asks to launch
- **THEN** the launch is seen

#### Scenario: Solo in a squall
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 during a squall, its patrol boat in port
- **WHEN** the player asks to launch the built raft
- **THEN** the launch is not seen and the raft route starts into the squall

#### Scenario: A swim is not a launch
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather, a player at energy 100 carrying binoculars
- **WHEN** they start binoculars-and-swim
- **THEN** the route starts, since a swim is not marked as seen at launch and the water rule still applies to the swimmer

### Requirement: A seen launch is a spot
A launch that would be seen SHALL first be a warning: the first press refuses with the line for its case ("Si zarpas ahora, te ve la lancha y viene." by day, "Con la luz encima te ven y vienen. Espera." in a searchlight), spends nothing and raises no alert. A second press by the same player within 6 s of the island's time is the seen launch. A seen launch SHALL NOT start: nothing is spent, the vessel stays on the beach and no rider leaves. The boat that saw it raises an alert on land on the starter, cause `launch`, as for any spot of a player on land: it lands its squad when it has one and none is ashore, otherwise it locks on or searches. When several boats see it, the first by member index raises it. With exactly 1 player, the shore squad hunts that player, and a capture follows "Capture outcome".

#### Scenario: Solo warned first
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather with a built raft at 100
- **WHEN** the player asks to launch once
- **THEN** nothing is seen, no alert is raised, the raft stays at 100 and the notice reads "Si zarpas ahora, te ve la lancha y viene."

#### Scenario: Solo spotted at launch
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather with a built raft at 100 and no squad ashore
- **WHEN** the player asks to launch twice within 6 s
- **THEN** the raft stays at 100 on the beach, the player stays on the island, and the patrol boat docks and lands its squad, whose search starts at the player's cell

#### Scenario: A press long after the warning
- **GIVEN** the same run, the player warned once
- **WHEN** they ask to launch again 6.5 s later
- **THEN** it is a new warning and nothing is seen

#### Scenario: Co-op party spotted
- **GIVEN** a 2-player run on the sandbar by day with a built raft and both players beside it
- **WHEN** the client asks to launch twice
- **THEN** neither player leaves, the alert names the client's player, and both peers see the boat dock

### Requirement: Boat chase at sea
A boat in sight that spots a swimmer SHALL leave its lap and chase them at twice the base swim speed (6 tiles/s) through deep water only. After 2 s within 1 tile it hauls them aboard, which captures them; nobody can free them there, so 10 s later (data) they are taken, if somebody is still free, while the boat goes on with its search or lap. The chase breaks when the swimmer dives, reaches shallows or land, or gets 10 tiles away; the alert then searches as usual, and a swimmer who reached land brings the squad. With 1 player a haul is a whole-party capture.

#### Scenario: Solo swimmer hauled aboard
- **GIVEN** a solo player swimming in deep water 6 tiles from a boat in sight, by day
- **WHEN** they keep swimming in the open sea
- **THEN** the boat closes in at 6 tiles/s, hauls them aboard after 2 s within 1 tile, and `la_captura` plays at once

#### Scenario: Into the shallows
- **GIVEN** a swimmer chased by a boat, 2 tiles from the shallows
- **WHEN** they reach shallow water
- **THEN** the boat stops at the edge of the deep water, the chase breaks and nobody is hauled aboard

#### Scenario: Under the boat
- **GIVEN** a solo swimmer chased by a boat at night
- **WHEN** they dive
- **THEN** the chase breaks, and the light sweeps round where they dived

#### Scenario: Ashore with the boat behind
- **GIVEN** a swimmer chased by a boat
- **WHEN** they reach land before being hauled aboard
- **THEN** the boat lands its squad, with the place they came ashore as the last known position

#### Scenario: Not kept aboard for the whole lap
- **GIVEN** a host and a client, the client's player hauled aboard a boat in sight and the host's player free ashore
- **WHEN** 10 s have passed
- **THEN** the client's player is taken, and the 60 s until they are set ashore begin

### Requirement: Soldier sight
Each soldier SHALL see in a cone ahead of it: 8 tiles and 120° by day, and a 6-tile, 60° flashlight at night. A player inside a soldier's cone who is not hidden fills their spot meter as a searchlight does. A spotted player is chased at 6.5 tiles/s, faster than a run, while they stay visible within the cone's length. Hidden players are never seen, and in weather that disables sight no soldier sees anyone. One player is seen by the same rules.

#### Scenario: Seen on open sand
- **GIVEN** a solo player standing on open sand by day, 4 tiles in front of a soldier
- **WHEN** 2 s pass
- **THEN** the player is spotted and the soldier runs at them

#### Scenario: Crouching in scrub
- **GIVEN** a solo player crouching on scrub 3 tiles in front of a soldier by day
- **WHEN** the soldier walks past
- **THEN** the player's spot meter stays at 0

#### Scenario: Running from a soldier in the open
- **GIVEN** a solo player spotted by a soldier 3 tiles behind them by day
- **WHEN** they run straight away at 6 tiles/s
- **THEN** the soldier gains on them at 6.5 tiles/s, the chase does not break over open ground, and the player is a captive at about 5 s

#### Scenario: A flashlight at night
- **GIVEN** a solo player standing on open sand at night, 7 tiles in front of a soldier
- **WHEN** 3 s pass
- **THEN** the player's spot meter stays at 0

### Requirement: Squad search
The squad SHALL search points in order: every lit fire on the island, nearest the landing first, then the last known position, then a random walk between land cells drawn from the run seed. Each soldier takes the next point nobody has taken. On arrival it searches the point for 3 s, which finds any hidden player within 3 tiles of it. With 1 player the search is the same.

#### Scenario: Hiding by your own fire
- **GIVEN** a solo player crouching on scrub 1 tile from their lit fire when a squad lands
- **WHEN** a soldier reaches the fire and searches it
- **THEN** the player is found within the 3 s and the soldier runs at them

#### Scenario: Hiding away from the search
- **GIVEN** a solo player spotted on open sand at night, who runs inland until the light loses them and then crouches on scrub more than 3 tiles from that place and from any lit fire
- **WHEN** the squad searches its points and walks the island for its 180 s
- **THEN** no soldier finds them

#### Scenario: Hiding where you were seen
- **GIVEN** a solo player spotted by a soldier by day, who crouches on a lone scrub cell while still inside its cone
- **WHEN** the soldier reaches that cell and searches it
- **THEN** the player is found within the 3 s

### Requirement: Last known position
The last known position SHALL be where a spotted player was last seen by a boat's lock or a soldier's chase: the cell where they hid, or where they left the lock's 10 tiles or the soldier's sight length. A newer one replaces it, and the nearest soldier that is not escorting or chasing goes to search it. With 1 player it works the same.

#### Scenario: Lost where they hid
- **GIVEN** a solo player locked by a boat's light at night, standing on sand beside scrub
- **WHEN** they crouch on the scrub
- **THEN** the last known position is that scrub cell

#### Scenario: Lost at the edge of the light
- **GIVEN** a solo player locked by a docked boat's light at night
- **WHEN** they walk inland until they are more than 10 tiles from the boat
- **THEN** the last known position is where they crossed the 10 tiles, and a soldier goes to search it

#### Scenario: The same search from the same seed
- **GIVEN** two solo runs with the same run seed, each with a squad landing at the same moment and place
- **WHEN** both squads finish their points and walk the island
- **THEN** both pick the same random-walk cells in the same order

### Requirement: The squad leaves
The squad SHALL leave when its 180 s search ends, but never sooner than 60 s after its latest capture. It leaves at once when no free player is left on the island, or when a squall comes. While its squad is out the boat SHALL stay docked whatever it sees: a player in the water turns its light on them and calls a line, and never starts a new alert or a chase. Leaving soldiers walk back to the dinghy, call their give-up line and row out with their captives, and the boat resumes its lap. With 1 player, a squad that caught nobody leaves after 180 s. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: A solo player outlasts the squad
- **GIVEN** a solo player hidden away from every search point when a squad lands
- **WHEN** 180 s pass
- **THEN** the soldiers walk back to the dinghy and row out, and the boat resumes its lap

#### Scenario: A late capture holds the squad
- **GIVEN** a host and a client, and a squad that captures the client's player 170 s into its search
- **WHEN** the search time runs out
- **THEN** the squad stays until 60 s after that capture, then leaves

#### Scenario: A squall recalls the squad
- **GIVEN** a squad ashore 40 s into its search
- **WHEN** a squall starts
- **THEN** the soldiers walk back and row out with any captives, and the boat leaves sight

#### Scenario: A captive still being led
- **GIVEN** a soldier leading a caught player to the dinghy, a teammate still free
- **WHEN** a squall sends the squad away
- **THEN** the soldier goes on to the dinghy with them, seats them and rows out with them

#### Scenario: A swimmer while the squad is ashore
- **GIVEN** a solo player and a squad 10 s into its search
- **WHEN** the boat sees the player swimming beside it, and they hide again
- **THEN** the boat stays docked with its light on them, and the squad still leaves when its 180 s are up

### Requirement: Captives
A captured player SHALL be a captive: they cannot move, use, craft or pick up, but keep quick chat, and their meters run as usual. Their soldier leads them at walking pace to the dinghy, then returns to the search; a soldier leading a captive does not search. The captive sits in the dinghy until freed or taken. A captive or taken player SHALL NOT board a launch or a route, the last tide's included; only the stolen dinghy (escape-routes `chalupa`) takes its captives along, and frees them. A soldier never captures a downed or dropped body, and the touch count resets when contact breaks. With 1 player the first capture is a whole-party capture.

#### Scenario: Led to the dinghy
- **GIVEN** a host and a client, and a soldier that captures the client's player 12 tiles from the landing
- **WHEN** the soldier leads them away
- **THEN** both peers show the captive following the soldier to the dinghy, where they sit, and the soldier walks back to its search

#### Scenario: A captive cannot act
- **GIVEN** a client whose player is a captive
- **WHEN** the client sends move, use and pick-up intents
- **THEN** the host ignores them, and the client's quick chat still reaches every peer

#### Scenario: Breaking contact
- **GIVEN** a solo player whom a soldier has touched for 0.5 s
- **WHEN** the player runs out of reach and the soldier touches them again 3 s later
- **THEN** the player is captured only after a fresh 1 s of touch

#### Scenario: A teammate launches past the dinghy
- **GIVEN** a host and a client, the client's player sitting captive within boarding reach of the raft
- **WHEN** the host's player launches it
- **THEN** only the host's player leaves, and the captive is still in the dinghy for the squad

### Requirement: Whole-party capture
A player SHALL count as free while living, connected, standing (not downed and not in a last stand) and not a captive, wherever they are, a rider in a crossing or waiting on the next shore included. When no free player is left and at least one player is a captive or taken, it is a whole-party capture, checked before Split parties loads an island: Capture outcome follows at once, and the downed and dropped bodies on the island go along. With 1 player, the first capture is one.

#### Scenario: A downed teammate goes along
- **GIVEN** a host and a client, the client's player downed with 40 s left
- **WHEN** a soldier captures the host's player
- **THEN** `la_captura` plays at once with both players, and after it the client's player stands at 30 health

#### Scenario: A rider waits on the next shore
- **GIVEN** a 2-player run whose first player has crossed and waits on the coast cay's shore
- **WHEN** a soldier captures the second player on the sandbar
- **THEN** it is not a whole-party capture, and the squad leaves at once with the captive

#### Scenario: The last free player dies
- **GIVEN** a 2-player run with one player sitting captive in the dinghy
- **WHEN** the only free player dies
- **THEN** it is a whole-party capture and `la_captura` plays with the captive

#### Scenario: The last free player dies after the squad has left
- **GIVEN** a 2-player run whose second player was taken, and whose first player is alone on the sandbar
- **WHEN** the first player dies
- **THEN** no island loads; it is a whole-party capture and `la_captura` plays with the taken player

### Requirement: Taken captives
When the squad leaves with captives, or the cutter rams a vessel, while a free player is left, each captive SHALL be taken: out of play like a rider waiting on the next shore (unhurt, meters frozen, their body unseen where it waits), with every item gone except keepsakes, and with their secret items laid on the landing beach (for a rammed rider, the beach of the island they left). They are drawn only in the guard's boat that has them, for as long as it is in sight ("The arrest is seen to its end"); whoever is rammed at sea, or taken with no dinghy out, is out of the picture at once. A taken captive has left the island for Split parties. A player a squad rowed away SHALL be set ashore again on that island 60 s later (data), on every peer: on a landing cell nobody stands on, in play and free, with the bag they were left, thirst at least 70 and hunger at least 50 (data), and, the first time that player is set ashore on that island, a jabita of 2 milordos and 1 compote (data). The host waits past that time while no free, connected player is on the island, while a squad is out or a raid is warned or marching there, and while the taken player is disconnected. The others read that they were taken, also one who is being rowed away with them; from when their view turns to a teammate until they are back their own HUD counts the time left; when they are back, everybody reads it. If the party leaves first they land with it on the next island loaded, as a rammed rider always does, and they join a later whole-party capture. No landing SHALL leave a player captive. Solo never gets here: a lone rider rammed is a whole-party capture. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: Taken, and back on the next island
- **GIVEN** a host and a client, the client's player taken with a knife, 2 rope and the Foto de la familia keepsake
- **WHEN** the host's player crosses to the coast cay within those 60 s
- **THEN** both players land on the coast cay, and the client's player holds only the Foto

#### Scenario: The compass stays behind
- **GIVEN** a host and a client, the client's player sitting captive with the broken compass
- **WHEN** the squad leaves and takes them
- **THEN** the compass lies on the landing beach on the host, and every peer sees it there

#### Scenario: The island empties
- **GIVEN** a 2-player run whose first player waits on the coast cay's shore, and whose second player is taken on the sandbar
- **WHEN** the squad has left
- **THEN** the coast cay loads, and both players land on it

#### Scenario: Rammed while a teammate is ashore
- **GIVEN** a host and a client, the client's player rammed with rope and the broken compass while the host's player is on the island
- **WHEN** the host's player later crosses
- **THEN** no scene played at the ram, the compass was laid on the beach left behind, and the client's player lands on the next island free, without the rope

#### Scenario: No gas for the transfer
- **GIVEN** a host and a client, the client's player rowed away with 2 rope 60 s ago, the host's player on their feet on the island and no squad out
- **WHEN** the time is up
- **THEN** both peers show the client's player on the landing beach, in play, without the rope and with 2 milordos and a compote, and both read that they are back

#### Scenario: One jabita an island
- **GIVEN** a player who has been set ashore once on this island
- **WHEN** they are rowed away and set ashore there again
- **THEN** they come back with an empty bag; on another island they are given a jabita again

#### Scenario: Nobody to come back to
- **GIVEN** a 3-player run on one island: one player waits on the next shore, one is downed, and one was rowed away more than 60 s ago
- **WHEN** nothing changes
- **THEN** the player rowed away stays out of play, and is set ashore once the downed player is back on their feet

#### Scenario: One player alone
- **GIVEN** a solo run
- **WHEN** a soldier captures the player
- **THEN** it is a whole-party capture and `la_captura` plays, and nobody is rowed away or waits

#### Scenario: Taken, and seen only in the boat
- **GIVEN** a host who is free and a client whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** the client is unhurt and their meters stand still, nobody is drawn on the landing, and both peers see them in the dinghy and then on the launch's deck, until it sails out of sight

#### Scenario: Two taken together
- **GIVEN** a host who is free and two clients seated in one dinghy
- **WHEN** the squad rows out with both
- **THEN** each of the two reads on the way that the other was taken, and their HUD counts the time left once their view has turned to the host

#### Scenario: Down when they were taken
- **GIVEN** a host who is free and a client who went down in the beached dinghy a second ago
- **WHEN** the squad rows out with them
- **THEN** no arrow over the landing sends the host there

### Requirement: The capture scene
Every whole-party capture on an island SHALL play `la_captura` on every peer. Rodríguez reads the interception act in formal Spanish and speaks Baracoa Spanish in person. After the act's heading he reads how the party was found: what began the alert that brought the boat, not what a soldier saw later. Lines address one captured player in the singular and two or more in the plural, and a party captured before in the run hears the second-capture opening. The host paces the lines, and every player is out of play while the scene plays. One player plays it alone.

#### Scenario: Alone with the captain
- **GIVEN** a solo player whose language is Spanish
- **WHEN** they are captured for the first time in the run
- **THEN** the scene's lines address them in the singular, the act is read in formal Spanish, and the scene ends with the outcome's lines

#### Scenario: Caught again
- **GIVEN** a solo run whose player was captured once and restarted
- **WHEN** they are captured again
- **THEN** the scene opens with the second-capture line

#### Scenario: Every peer reads the same line
- **GIVEN** a host and a client in a whole-party capture
- **WHEN** the scene plays
- **THEN** both peers show the same line at the same time, and neither player can move

#### Scenario: Joining during the scene
- **GIVEN** a host in a whole-party capture, its scene on its third line
- **WHEN** a client joins
- **THEN** the client sees the scene from its current line, stays out of play, and lands with the party

#### Scenario: Solo, how they were found
- **GIVEN** a solo player whose fire brought the boat and whom a soldier then saw and caught
- **WHEN** the act is read
- **THEN** its second line says "Medio de localización: humo en la costa, visible desde la embarcación."

### Requirement: Persuasion check
The host SHALL decide `la_captura` by one check: it passes when a captured, standing player has the Maestro or Médico background and morale 60 or more, and then that player's plea is shown. A player with no background never passes. A party that used the almendrón and fails gets the car variant (escape-routes "Almendrón capture"). In a run that stole a guard's dinghy a check that passes still shows the plea but releases nobody (guardacostas-stealth "Rodríguez remembers the dinghy"). The check SHALL release the party once a run (the run flag `captura_suelta`, set by that release, for the whole party whoever speaks), and the captain says so as he lets them go. A later check that passes still shows the plea; Rodríguez then answers «Un favor es como el pollo de la libreta: toca uno, y ya te lo di. Pa'trás, pa'l cayo de antes.» and the scene ends as when it fails. Caridad's letter (el-trato) speaks for a party whose favour is spent. With 1 player, only that player is checked.

#### Scenario: No background, no way out
- **GIVEN** a solo player with no background and morale 90
- **WHEN** they are captured
- **THEN** the check fails and they restart the previous island

#### Scenario: One good speaker is enough
- **GIVEN** a host and a client both captured: a Maestro with morale 50 and a Médico with morale 70
- **WHEN** the check is made
- **THEN** it passes, and the Médico's plea is shown

#### Scenario: The car went down
- **GIVEN** a solo run that crossed in the almendrón, whose player is captured with the check failing
- **WHEN** the scene plays
- **THEN** the car variant's lines play and `almendron_hundido` is set

#### Scenario: The plea after the dinghy
- **GIVEN** a solo Maestro with morale 80 in a run that stole a guard's dinghy
- **WHEN** they are captured
- **THEN** the check passes and the Maestro's plea is shown, but the party is sent back as when it fails

#### Scenario: One favour a run
- **GIVEN** a solo Médico with morale 70 who was released once in this run
- **WHEN** they are captured on a later island, with no letter
- **THEN** their plea is shown, Rodríguez turns it down, and they restart the previous island without their fire sources

#### Scenario: The letter after the favour
- **GIVEN** a solo Médico with morale 70 whose favour is spent, carrying Caridad's letter, the letter's deal unspent
- **WHEN** they are captured
- **THEN** Rodríguez lets them go for the letter

### Requirement: Release at the next island
When the check passes, the party SHALL land on the next island its current island leads to, on the landing cells within 5 tiles of each other, keeping every item and meter, with no vessel beached. Downed players taken along stand at 30 health. That island counts as reached. When no island follows the current one (the journey's last island), the party SHALL instead be set down on the current island's landing cells, keeping every item and meter, with the island's patrol standing off as after any capture, and the run goes on; a second capture on that visit is el-acta's. The same holds for every outcome that releases the party (Marisol's, the letter's). With 1 player, they land alone on the first landing cell.

#### Scenario: A solo player released from the sandbar
- **GIVEN** a solo Médico with morale 65 captured on the sandbar, holding a lighter and 3 rope
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell holding the lighter and the 3 rope, and the raft build site is empty

#### Scenario: Released from the last island
- **GIVEN** a solo Médico with morale 65 captured on the coast cay, the last island of a two-island journey, holding a lighter
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell still holding the lighter, the run goes on with no run summary, and the coast cay's patrol is in port

#### Scenario: The letter on the last island
- **GIVEN** a solo player with no background carrying Caridad's letter, captured on the last island of the journey
- **WHEN** Rodríguez lets the party go
- **THEN** the player stands on that island's first landing cell with the letter, and the run goes on

### Requirement: Island history
The host SHALL keep the run's island history: each island the party has stood on, in order, with its index. The previous island is the last on-graph island before the current one: on island 1 it is island 1, and the secret cay is never it. Islands reached is the highest index reached, so a restart or a second arrival never counts an island twice (Experiencia points included). Every peer counts the same islands reached. The same holds with 1 player. A client that joins or rejoins SHALL get the host's history with the world state and hold it before its island is built (each island and index once, at its latest stay); it takes only indexes of the journey with an id. With exactly 1 player, offline, the history is their own and nothing is sent.

#### Scenario: Counted once
- **GIVEN** a 1-player run captured on island 3, restarted on island 2, and arriving on island 3 again
- **WHEN** the islands reached are counted
- **THEN** they are 3

#### Scenario: Both peers count the same
- **GIVEN** a host and a client whose whole party was captured on the coast cay and restarted the sandbar
- **WHEN** the run ends there
- **THEN** both peers' run summaries show 2 islands reached

#### Scenario: A friend who was not there
- **GIVEN** a party that has stood on the secret cay and sailed on, and passed a fork
- **WHEN** a friend joins, or drops and rejoins, on a later island
- **THEN** their history holds the islands the party stood on: the needle is not offered again, and the libreta inks the island taken at the fork

### Requirement: Capture on every peer
The host SHALL decide every chase, touch, capture, rescue, check and outcome, and a client never captures or frees by claiming it. Every peer SHALL see the soldiers, the dinghy, each captive and the scene's current line, a client that joins while the squad is ashore included. One offline player is the host, and nothing goes over a network.

#### Scenario: A client frees a captive
- **GIVEN** a host and a client, the host's player captive in the dinghy with every soldier more than 3 tiles away
- **WHEN** the client's player holds interact on them for 1 s
- **THEN** the host frees them, and both peers show them standing

#### Scenario: A client cannot free from afar
- **GIVEN** a host and a client, the host's player captive and the client's player 6 tiles away
- **WHEN** the client holds interact toward the captive
- **THEN** the host frees nobody and the captive stays a captive

#### Scenario: Joining while the squad is ashore
- **GIVEN** a host whose island has a squad ashore with one captive in the dinghy
- **WHEN** a client joins
- **THEN** the client sees the three soldiers where the host has them, the dinghy on the beach and the captive in it

### Requirement: Capture cues
Every peer SHALL show a rope mark over each captive, and the open-eye mark while a soldier's sight fills a meter. A free player in reach of a captive SHALL see an "[E] Soltar" prompt with a 1 s ring, shown only while no soldier is within 3 tiles of the captive. Every peer SHALL show the squad's calls in call windows when it lands, spots a player and leaves, in formal Spanish when the language is Spanish. A solo player sees every cue but the prompt.

#### Scenario: The rope mark
- **GIVEN** a host and a client, the client's player captive
- **WHEN** both peers draw the island
- **THEN** both show the rope mark over that player, and neither shows it once they are freed

#### Scenario: No prompt while a guard is near
- **GIVEN** a free player 1 tile from a captive, with a soldier 2 tiles from the captive
- **WHEN** the soldier walks 4 tiles away
- **THEN** the "[E] Soltar" prompt appears only then

#### Scenario: A solo player hears the landing
- **GIVEN** a solo player whose language is Spanish
- **WHEN** a squad lands
- **THEN** one of the squad's Spanish landing calls shows in a call window over a soldier

#### Scenario: A client reads the squad's call
- **GIVEN** a host and a client on the sandbar, a squad ashore
- **WHEN** a soldier spots the client's player
- **THEN** both peers show the same spot call in a call window over the soldier giving chase

### Requirement: Shore squad data
Each patrol kind's response SHALL be data: chase factor and haul; the squad's size, landing speed, search length, point search, grace and soldier creature; the soldiers' sight by day and night and chase speed; the capture touch; the free hold and radius; the persuasion morale and backgrounds; the scene; and the squad's calls in Spanish and English. A new patrol kind with these behaviors needs no script edit.

#### Scenario: Retuned by data
- **GIVEN** a copy of the patrol boat's file with a 2-soldier squad and a 120 s search
- **WHEN** a solo island is set up with it and a squad lands
- **THEN** two soldiers search for 120 s, with no script changed

#### Scenario: The capture content passes the content check
- **GIVEN** the game's content
- **WHEN** the content check runs
- **THEN** the shore soldier, Rodríguez and `beat_la_captura` load with no problems, and the patrol boat's squad, scene and commander references resolve

### Requirement: Call windows
A loudhailer line, a squad call or a word from a companion ("Word gets round") SHALL show on every peer in a small bordered window of the HUD, in its small font, at its speaker: its words at most 160 px wide and 4 lines tall, the coast guard's own calls at most 3, kept inside the view and clear of the HUD's windows and of any other call on show. It SHALL stand over a speaker who is on the picture, or under, left or right of them where it would lie on a player, a guard or a boat, and keep the side it took until it would lie on somebody there. With no height free over or under them, between a letter and what is being said, it SHALL stand beside what is in the way, at the nearest place a tail's length off it that is clear, and only with no such place cover anything. The calls of a speaker off the picture SHALL have one place, at the top in the middle, under the rows of the day and what hangs from them, with the tail toward the speaker; with the middle full from there to the bottom, they stand beside what fills it by the same rule, and so do those of whoever speaks at sea with no height free. It stays for 1 s plus 1 s per 15 characters, at least 3 s. Every shipped call fits in both languages. A companion who speaks aboard a crossing is seen by that crossing's riders alone, and its window goes under the vessel, out to the side the speaker sits on, pushed further out past the prompt; every other call is seen by the players on the island, and what a companion called out as a vessel left also by whoever left on it, where it was, with no tail (ui-shell "A goodbye is read whole"). A solo player sees every call made where they are.

#### Scenario: The longest call fits
- **GIVEN** every alert, give-up, landing, spot and leaving line of every patrol, in Spanish and in English
- **WHEN** each is laid out in a call window
- **THEN** none takes more than 3 lines, and no companion's word more than 4

#### Scenario: Readable at 1x
- **GIVEN** a solo player at night with the boat's light on them
- **WHEN** the boat starts an alert
- **THEN** the line shows in a window with a dark fill and a 1 px frame, in the HUD's small font, and stays for at least 3 s

#### Scenario: A speaker off screen
- **GIVEN** a solo player whose camera does not show the boat
- **WHEN** the boat gives up its alert
- **THEN** the give-up line shows in a window at the top of the view, in the middle, its tail toward the boat

#### Scenario: Two calls and a note
- **GIVEN** a solo player reading a note under the clock and two boats calling from past the top of the view
- **WHEN** both calls show
- **THEN** neither covers the note, the clock or the other

#### Scenario: Solo, a call at sea
- **GIVEN** a solo player on a raft, the prompt to tie down under it and a companion seated at its west end
- **WHEN** the companion speaks
- **THEN** the window shows under the raft, to the west of the prompt, covering neither the prompt nor the sea ahead

#### Scenario: Solo, the loudhailer beside its boat
- **GIVEN** a solo player on the beach and the dinghy with three guards on the picture, one of whom calls
- **WHEN** the call shows
- **THEN** its window lies on no guard, not on the player and not on the dinghy, and stays on its side until it ends or one of them comes under it

#### Scenario: Solo, a letter above and words below
- **GIVEN** a solo player, offline, with a found letter up under the clock, a line of their own under them and a companion's bubble between the two
- **WHEN** another companion calls out, and there is no height free over them for its window
- **THEN** the window stands to the side, over no word of the letter or of the bubbles, its tail toward whoever called

#### Scenario: Solo, somebody off the picture and the middle full
- **GIVEN** a solo player, offline, with large letters, the goal under the clock, a companion's bubble under that, a line of their own under them, and the name of what they hold over the pockets
- **WHEN** somebody past the top of the picture calls out
- **THEN** the window stands to the side of all that, inside the picture, and every word of it and of the others is read

### Requirement: Capture staging
While `la_captura` plays, every peer SHALL stage it: black bars slide in at the top and bottom, fast and then settling, in whole pixels, and the run HUD hides all but the scene panel, the quick-chat wheel and the plates of what teammates say with it. It is one movement: while the bars come, the HUD thins away in four even steps over 0.2 s, the strip goes down as a copy, and the scene panel slides up 4 px into its place with the lower bar; at the end the bars, the panel and the HUD go back the same way. To everything that asks, a piece is hidden, or back, from the first frame, and each gets back the alpha it had. While a line is being written its speaker's portrait bobs one pixel, six times a second; it rests at a comma or a full stop and is still once the line is whole. The panel shows the speaker's 32×32 portrait, from the NPC's data, or for a player's plea that player's own figure, in the look they picked and their clothing colours. Each peer's view frames the boat that made the capture, whichever other boat sails by nearer, and its landing while its squad is ashore; the framed place is a place of the world, brought back towards this peer's own captive for as long as they would otherwise be out of the picture, and nothing that moves the player's body moves the view. Only a captive holds the view: whoever was dead before it, or is down and nobody's captive, sees the boat and the captives, wherever their own body lies. The boat that made the capture is the one that has somebody: the one this player sits in before any other, then the one whose squad has somebody, then the one with somebody on its deck, and only then one whose squad is out with nobody. A peer that hears who was caught, or that it was its own player, after the scene has begun SHALL see the view go over from where it is, without a jump. With no boat in sight the view stays. A capture by a cutter's ram at sea stands before the open sea instead, in the light of the hour, with that cutter (the guardacostas' or the American one) lying in the middle: the island the crossing left is not seen until the scene ends. The host tells every peer, and a joiner, which backdrop it is. A solo player sees the same staging.

#### Scenario: A solo player's capture is staged
- **GIVEN** a solo player caught by a soldier on the sandbar
- **WHEN** `la_captura` starts
- **THEN** the bars slide in, the meters, strip, marks and chips are hidden, the panel shows Rodríguez's portrait, and the view frames the docked boat and the beached dinghy

#### Scenario: The plea shows the pleader
- **GIVEN** a host and a client in a whole-party capture, the client's player pleading
- **WHEN** the plea line shows
- **THEN** both peers show the client's figure in its clothing colours as the portrait, with the client's name

#### Scenario: The HUD comes back
- **GIVEN** a solo player whose capture scene is playing
- **WHEN** the scene ends
- **THEN** the bars slide out and the run HUD shows again as before the scene

#### Scenario: Solo, rammed at sea
- **GIVEN** a solo player whose raft the American cutter rams
- **WHEN** Lieutenant Delgado's scene plays
- **THEN** behind it is the open sea with the white cutter, and no island and no other boat

#### Scenario: Solo, one movement
- **GIVEN** a solo player whose capture scene starts
- **WHEN** 0.2 s have passed
- **THEN** the meters were seen at three, two and one quarters and are gone, the panel is in its place, the bars are most of the way in, and no text of the scene came later than before

#### Scenario: Solo, the officer talks
- **GIVEN** a solo player reading Rodríguez's line as it is written
- **WHEN** the line reaches a full stop, and then its end
- **THEN** his portrait rests for a moment at the full stop, goes on, and is still at the end

#### Scenario: Solo, a picked look
- **GIVEN** exactly one offline player who picked a woman's body, caught by the coast guard
- **WHEN** a line of hers shows
- **THEN** its portrait is her figure, not the first seat's man

#### Scenario: Solo, seated in the dinghy
- **GIVEN** exactly one offline player led to a dinghy on the other side of the island from where they were caught
- **WHEN** the soldier seats them in it, and when the boat rows out with them
- **THEN** the view moves no faster than it was moving, and at every moment of the scene the captive, or the boat they sit in, is inside the picture

#### Scenario: Solo, two launches
- **GIVEN** exactly one offline player in the hands of one launch's squad, while a second launch sails by nearer to them
- **WHEN** the captain's scene plays
- **THEN** the view is on the first one and its landing, and does not go off with the second

#### Scenario: A dead friend sees it too
- **GIVEN** a host and a client, the client's player dead far inland
- **WHEN** the host's player, the last one free, is caught
- **THEN** the client's view goes to the boat and its landing, as the host's does

#### Scenario: A friend who is down sees it too
- **GIVEN** a host and a client, the client's player down far inland and nobody's captive
- **WHEN** the host's player, the last one free, is caught on the beach
- **THEN** the client's view goes to the boat and its landing, and not to the place where they lie

#### Scenario: Two launches, and a dead friend
- **GIVEN** a host and a client, the client's player dead, one launch's squad ashore with nobody in its hands
- **WHEN** a second launch hauls the host's player, the last one free, out of the water
- **THEN** both peers' views are on the second launch

#### Scenario: Solo, told late
- **GIVEN** exactly one offline player far from the boat, and a view that has gone to the boat before it is known that they are its captive
- **WHEN** it is known
- **THEN** the view goes back towards them step by step, and never jumps

### Requirement: Capture advance cue
Once the current line of `la_captura` is fully shown, a blinking arrow with the interact key's glyph SHALL show in the panel on every peer whose press skips the line: the host and a solo player. Every other peer shows a thin bar under the line that drains over the line's hold. The glyph follows the device the player last used.

#### Scenario: A solo player sees the arrow
- **GIVEN** a solo player whose keyboard was used last, in a capture scene
- **WHEN** the current line is fully revealed
- **THEN** a blinking arrow with "[E]" shows in the panel, and pressing interact shows the next line

#### Scenario: A client sees the hold drain
- **GIVEN** a host and a client in a capture scene
- **WHEN** the current line is fully revealed
- **THEN** the host shows the arrow, and the client shows no arrow and a bar that empties as the line's hold runs out

### Requirement: Capture line pacing
The host SHALL hold each line of `la_captura` for 1 s plus 1 s per 15 characters, but never less than its reveal at 40 characters a second plus 2 s. Every peer shows the same line at the same time. A skip by the host, or by a solo player, still shows the next line at once.

#### Scenario: The act is held long enough to read
- **GIVEN** a solo player in a capture scene
- **WHEN** the 135-character interception act shows
- **THEN** it stays 10 s before the next line

#### Scenario: A short line keeps its reveal and 2 s
- **GIVEN** a line of 20 characters
- **WHEN** the host holds it
- **THEN** it stays 2.5 s, its reveal plus 2 s

### Requirement: Confiscation notice
After `la_captura` ends, each peer SHALL name in its HUD's notice row, for 5 s after the party lands, what the scene's outcome took from that peer's own player: "Te quitaron:" and the items' names in that peer's language, from the host's record of what was removed. A player who lost nothing sees no notice. A solo player sees their own.

#### Scenario: A solo player loses the lighter
- **GIVEN** a solo player carrying a fosforera (lighter) and a coconut, whose capture restarts the previous island
- **WHEN** the party lands
- **THEN** the notice reads "Te quitaron: Fosforera" for 5 s, and the coconut is not named

#### Scenario: A release takes nothing
- **GIVEN** a solo Médico at morale 65 who talks their way out
- **WHEN** the party lands on the next island
- **THEN** no confiscation notice shows

#### Scenario: Each peer names its own loss
- **GIVEN** a host carrying a lighter and a client carrying nothing that lights fire, caught together
- **WHEN** the party lands on the previous island
- **THEN** the host's notice names the lighter and the client shows none

### Requirement: Stepped landing warning
While a patrol boat's squad rows in to its landing, every peer SHALL be warned in the steps the cue data names (3 or 4, as rising fractions of the dinghy's row, `Creature.dinghy_t`): each time the row passes a step's fraction the peer's player hears that step's cue once, each step louder than the one before and no lower in pitch, panned to the side of the viewer the landing cell is on (centred when it is straight ahead or behind, fully to one side at the data's distance). The first step sounds as the dinghy sets out. The steps derive only from the host's synced row, so a shorter row plays them closer together and a row that jumps plays only the step reached; nothing plays once the squad is ashore, rowing out or gone. A boat first seen while already rowing in plays nothing for the steps it has passed. A player who has left the island hears none. The warning needs no teammate: one offline player hears and sees it the same.

#### Scenario: Solo hears four rising steps from the east
- **GIVEN** one offline player on the sandbar and the patrol boat's squad rowing in to a landing 8 tiles east of them
- **WHEN** the row goes from 0 to 1
- **THEN** exactly four cues play, at 0, 0.35, 0.65 and 0.88 of the row, each louder than the last, every one panned to the right, and none after the squad is ashore

#### Scenario: A landing to the west
- **GIVEN** the same player and a landing 8 tiles west of them
- **WHEN** the dinghy sets out
- **THEN** the first step plays panned to the left

#### Scenario: A row that jumps
- **GIVEN** the first step has played
- **WHEN** the next row value this peer sees is 0.95
- **THEN** one cue plays, the last and loudest step

#### Scenario: Seen mid-row
- **GIVEN** a HUD that first sees the boat with its row at 0.5
- **WHEN** it reads the boat
- **THEN** nothing plays; when the row reaches 0.7 the third step plays

### Requirement: The landing warning is drawn on the horizon band
While a squad rows in, the HUD's horizon band SHALL show the patrol's boat chip (the day or night hull, steady, not blinking) at the bearing of the landing cell from the viewing player, slid clear of the top windows as the horizon chip is, with a row of pips under it in the same small window, one per step of the landing warning; the pips for the steps the row has reached are whole and lit, and the rest are hollow. The mark is gone when the squad is ashore and while a screen is over the run. It has no text.

#### Scenario: Pips count the steps for a solo player
- **GIVEN** one offline player and a squad rowing in 8 tiles east of them
- **WHEN** the row is at 0, 0.36, 0.66 and 0.9
- **THEN** the band shows one more mark, a boat in its right half with four pips under it, and 1, 2, 3 and 4 of them are lit

#### Scenario: Ashore
- **GIVEN** that mark
- **WHEN** the squad steps ashore
- **THEN** the mark is gone

### Requirement: Pisadas
The local player SHALL hear and see how far their own movement carries to the island's patrol. The distance is the one the patrol boat's own rule uses (`PatrolTriggers.movement_reach_tiles`, by which `water_spots` judges): the boat's `water_spot_radius_tiles` while swimming or floating with sight working, and nothing for a dive, for any movement on land, in a weather that disables sight, or on an island with no patrol; with several boats, the longest. Each stroke in the water plays a stroke, centred, at a level that runs from the data's quiet level (nothing carries) to its loud level (the movement carries as far as a noise the boat answers, `noise_alert_min_radius_tiles`). Whoever is drawn on their feet in the shallows plays a wet step for each stride in place of the strokes ("Wading is walked") and carries exactly as far: with either foot as loud to the ear as the stroke would be where it carries, and a walker's step where it does not. Each stride on land plays the step of the ground under the player ("Steps by ground"), centred, always under the loud level. Each step or stroke whose movement carries also draws a ripple at the player's feet that grows to exactly that distance and fades; a movement that does not carry draws none. A player keeping still while their movement carries (floating) ripples at the data's interval, with a stroke, or with no sound when they are drawn standing on their feet. The part of a stride walked so far SHALL be kept until the player has stood still for `stopped_s`, so steps and strokes are the same on a screen that draws faster than the simulation runs. A dead, downed, captive, taken, dragged or departed player makes no step, and neither does one who is still falling through the air. Each peer hears and sees this only of its own player (a friend's steps and strokes are heard as audio "Whoever walks near is heard" and "A friend who swims is heard" say); one offline player gets it unchanged.

#### Scenario: Solo swims near the patrol's island
- **GIVEN** one offline player on the sandbar, whose patrol boat has a water radius of 6 tiles and answers noises of 8 tiles
- **WHEN** they swim 2.5 tiles
- **THEN** two strokes play, louder than any step on land (three quarters of the way from quiet to loud), and each draws a ripple that grows to 96 px

#### Scenario: Solo wades near the patrol's island
- **GIVEN** the same player with the water to their knees
- **WHEN** they walk along the shore, and then stand still for five seconds
- **THEN** each step is as loud as a stroke there and draws a ripple that grows to 96 px
- **AND** while they stand the ripple goes on every 1.6 s, and no step and no stroke is heard

#### Scenario: Diving, land and fog
- **GIVEN** the same player
- **WHEN** they dive 2.5 tiles, or swim in a weather that disables sight
- **THEN** every stroke plays at the quiet level and no ripple is drawn
- **AND** walking, running or crouching 2 tiles draws none either

#### Scenario: The ring is the boat's rule
- **GIVEN** any movement and weather
- **WHEN** a boat in sight is just inside the ripple's reach, and when it is just outside
- **THEN** the boat's water rule spots the player in the first case, when there is a ripple at all, and never in the second

#### Scenario: Retuning the boat retunes the cue
- **GIVEN** the patrol's data changed to a water radius of 3 tiles and a noise radius of 12
- **WHEN** the player swims
- **THEN** the ripple reaches 3 tiles and the stroke plays a quarter of the way from quiet to loud

#### Scenario: Solo, a fast screen
- **GIVEN** one offline player whose screen draws four pictures for each step of the simulation
- **WHEN** they walk six tiles
- **THEN** they hear as many steps as on a screen that draws one

### Requirement: The patrol cues never change the simulation
The landing warning and Pisadas SHALL only read state the peer already holds. They write nothing to a boat, a body, the session or the noise bus, add no synced property, RPC or autoload, and the ripple is a drawing on the local peer alone.

#### Scenario: Thirty frames of cues
- **GIVEN** one offline player swimming while a squad rows in
- **WHEN** the cues and the band run for 30 frames
- **THEN** the boat's state, landing, row and serials and the player's position, movement, stealth state and meters are unchanged

### Requirement: Flare decoy
A patrol boat in sight, with sight working, SHALL go to look at a burning flare within its patrol's `decoy_sight_tiles`, once per flare, the nearest first. On its lap or searching it raises an alert at the flare with cause `flare`, landing its squad there by the land-alert rule when it can. Locked on a player, it drops the lock and alerts at the flare. With its squad ashore, the squad's last known position becomes the flare's cell and the light turns to it. A boat chasing a swimmer ignores flares. While a flare the boat went for still burns, every spot of a player by that boat (the meter, the light term, a seen launch) is dropped; when it stops burning the boat spots again. A patrol whose `decoy_sight_tiles` is 0, a boat not in sight, and any boat in fog ignore flares. Soldiers ashore are not blinded. A lone player's flare draws the boat by the same rule.

#### Scenario: Solo points the patrol elsewhere
- **GIVEN** one offline player and a patrol boat on its lap, and a flare burning within 18 tiles of the boat
- **WHEN** the boat's next tick comes
- **THEN** it alerts once with cause `flare` at the flare's place, and a spot of the player by that boat changes nothing while the flare burns

#### Scenario: The flare dies
- **GIVEN** that boat, and the flare burnt out
- **WHEN** the player is spotted
- **THEN** the boat locks on them

#### Scenario: A lock breaks for a flare
- **GIVEN** a boat locked on a player
- **WHEN** a flare starts to burn within its sight
- **THEN** the boat has no locked player and searches at the flare

#### Scenario: Fog and the horizon
- **GIVEN** a burning flare
- **WHEN** the weather disables sight, or the boat is still on the horizon
- **THEN** the boat does not alert

### Requirement: Informing brings the patrol sooner
When an informer's grace ends unpaid the host SHALL bring the patrol sooner by the patrol's own means: every patrol boat of that island that is away is put at the start of its approach (its loop clock), and an island whose patrol roll left it without a boat gets the boats its own patrol rule names. From then on, until he is paid or the day changes, the informer SHALL make a noise at his position every `signal_every_s` seconds of radius `signal_noise_tiles`, which patrols hear by the existing noise trigger (a boat in sight, a radius at least the patrol's minimum) and answer as they answer any noise. The run flag `chivato_informed` SHALL be set. The informer adds no new trigger and never reports a position himself. A lone player faces the same patrol as any party.

#### Scenario: Solo, unpaid, the boat comes now
- **GIVEN** one offline player on the informer's island whose patrol boat is away with most of its loop left
- **WHEN** his grace ends unpaid
- **THEN** the boat is at the start of its approach on that tick and the run flag is set

#### Scenario: An island the roll left empty
- **GIVEN** the informer's island rolled no patrol boat
- **WHEN** he informs
- **THEN** the island has the boats of its own patrol rule

#### Scenario: His signal is an ordinary noise
- **GIVEN** he has informed and a boat is in sight
- **WHEN** 20 s pass
- **THEN** a noise of 12 tiles was made at his position and the boat heard it by the noise trigger

#### Scenario: A late tribute
- **GIVEN** he has informed
- **WHEN** a player pays the tribute
- **THEN** no further signal is made that day

### Requirement: Seen by your own light
In the phases a patrol's searchlight is on, with sight working, a player standing in the pool of a lit light SHALL count as lit for the spot meter, without the beam or a cone, by any of that patrol's boats in sight within the light's `seen_tiles` times the patrol's `light_sight_factor`, and by any of its soldiers ashore within `seen_tiles` times `soldier_light_sight_factor`, from any side. The meter fills and spots by its own rule, on the numbers of the nearest source. A player with a lit light in hand is never hidden. A patrol whose factor is 0 ignores lights; fog blinds the rule; by day it does not apply. A lone player is seen by the same rule.

#### Scenario: Solo carries a lamp past a boat
- **GIVEN** one offline player at night, 8 tiles from a patrol boat on its lap and outside its beam
- **WHEN** 4 s pass in the dark, then they hold a lit chismosa for 2.5 s
- **THEN** the meter stayed at 0 in the dark, and with the lamp it filled and the boat alerts

#### Scenario: Beyond the lamp's reach
- **GIVEN** the same player 12 tiles from the boat with a lit chismosa (seen from 11)
- **WHEN** 1 s passes
- **THEN** the meter does not fill

#### Scenario: Nobody hides with a lit lamp
- **GIVEN** a player in the hidden state holding a lit chismosa within the boat's light reach
- **WHEN** 0.5 s pass
- **THEN** the meter fills by 0.5 s

### Requirement: Smouldering scrub
At midday, under a weather at least as hot as `min_heat_mult` that does not put fires out, from island `first_island_index` on, the host SHALL roll every `check_every_s` seconds for a patch of scrub to start smoking: `chance_near_fire` when a fire has been lit on this island this stay, `chance_random` otherwise; at most `max_per_day` a day and never while one smokes. The patch starts in a cell of the tuning's terrain at least `player_min_tiles` from every living player, preferring cells within `near_fire_tiles` of where a fire burned and then cells within `player_max_tiles` of a player; with no such cell nothing starts. For `window_s` it smoulders and is nothing to a patrol. Any player who holds interact on it for `stamp_hold_s` puts it out. Not put out, it flares: for `smoke_s` it is smoke as a lit fire's is, read by the patrol's smoke trigger and the squad's search exactly as a fire, and then burns out. A weather that puts fires out ends it after that weather's `fire_extinguish_s`. The patch, its prompt and its two looks are shown on every peer; only the host starts, flares and ends it. A lone player stamps it out alone.

#### Scenario: Solo stamps it out in time
- **GIVEN** one offline player on island 3 and a patch that started 40 s ago
- **WHEN** they hold interact on it for 2 s
- **THEN** the patch is gone and no smoke was raised for a patrol

#### Scenario: Left alone it draws the patrol
- **GIVEN** a patch 5 tiles from the sea, by day, and a patrol boat in sight
- **WHEN** 45 s pass with nobody stamping it
- **THEN** it has flared, it is a smoke source, and the boat's smoke rule alerts on it once this lap

#### Scenario: Never two, one a day
- **GIVEN** a tuning whose odds are 1 and a patch smoking
- **WHEN** more rolls come due, and after it is stamped out, the rest of that midday
- **THEN** no second patch starts that day; the next day one does

#### Scenario: A squall puts it out
- **GIVEN** a flared patch
- **WHEN** a squall falls on it for 5 s
- **THEN** it is out and is no smoke source

#### Scenario: Not at night, in the wet or on the first island
- **GIVEN** odds of 1
- **WHEN** it is not midday, or a squall blows, or the party is on island 1
- **THEN** nothing starts

### Requirement: Vigilance rises with the stay
Each island SHALL have a vigilance level that rises with the party's stay there while a raft is on its beach (`CreatureWorld.stay_s`, every island, the first included): level 1 at the patrol data's first `vigil_after_s`, level 2 at the second. The stay holds while a launch from the raft would wait for the dark (a boat would see it and its searchlight is off in this phase, the rule the objective row reads), so waiting as the row says is not counted; at night and in a squall it runs. It holds as well while the island's hurricane is warned or blowing (weather-daynight "Hurricane boss"), when nothing can leave. No level rises inside the landing grace. The host decides it; each patrol boat carries it as its synced `vigilance`. With exactly 1 player the same holds.

#### Scenario: Solo, a long stay
- **GIVEN** a run with exactly 1 player, offline, on an island with one patrol boat and a raft on the beach
- **WHEN** the stay reaches the first threshold, then the second
- **THEN** the boat's vigilance is 1, then 2, and it was 0 before the first

#### Scenario: Building is not waiting
- **GIVEN** a solo player on the first island with no raft built
- **WHEN** time passes
- **THEN** the stay does not grow; once a raft is on the beach it grows with time at night

#### Scenario: Waiting for the dark is not waiting
- **GIVEN** a solo player on the sandbar at 14:00 in calm weather with the raft built and the row reading "Espera la noche pa' zarpar"
- **WHEN** 5 s pass, then 5 s at night, then 5 s at 14:00 in a squall
- **THEN** the stay does not grow by day, and grows 5 s at night and 5 s in the squall

#### Scenario: Just landed
- **GIVEN** an island reached by a crossing, with a stay past both thresholds
- **WHEN** less than `landing_squad_grace_s` has passed since the landing
- **THEN** the vigilance is 0

#### Scenario: Solo waits out the hurricane
- **GIVEN** a solo player, offline, just landed on the storm key with the raft on its beach
- **WHEN** the hurricane is warned, blows and passes
- **THEN** the stay is 0 when it has passed and grows from then on

### Requirement: What each vigilance level changes
At each level the boat SHALL use its patrol data's per-level numbers: a shorter away stretch (`vigil_away_cut_s`, never under 10 s away), a longer searchlight reach (`vigil_range_add_tiles`), a longer squad search (`vigil_search_add_s`) and a faster spot fill (`vigil_spot_fill_mult`). A boat away past the shorter period starts its horizon warning at once.

#### Scenario: The launch is seen from farther
- **GIVEN** a solo player at night and a boat in its lap whose beam points at a launch 11.5 tiles away
- **WHEN** the vigilance goes from 0 to 1
- **THEN** the launch is not seen at 0 (reach 10 tiles) and is seen at 1 (reach 12 tiles)

#### Scenario: Never unannounced
- **GIVEN** a boat 170 s into its 180 s period, out of sight
- **WHEN** the vigilance rises to 2 (a 130 s period)
- **THEN** the boat is on the horizon with its warning starting, not in its lap

### Requirement: The sweep
At `vigil_sweep_level` each of the island's own boats SHALL, once, the first time it is on its lap and no squad is ashore on the island, land its squad with no alert (cause `sweep`, no last known position). The island's own boats are the ones its roll gave (one on the sandbar, one or two on a coast-chain island). The extra boats a bigger party brings (Patrol count: one more per 2 players) SHALL patrol, watch and raise alerts as the others do but SHALL NOT sweep, so a party meets the same sweeps on an island as one player would. A sweep's squad first searches up to `vigil_sweep_points` hiding places (scrub, mangrove), nearest its landing first and spaced twice `point_search_tiles` apart, then walks. With exactly 1 player there are no extra boats, so every boat sweeps once, as before.

#### Scenario: Solo, the sweep comes
- **GIVEN** a run with exactly 1 player, offline, a boat out of sight and a stay past the second threshold
- **WHEN** the boat comes onto its lap
- **THEN** it docks once with cause `sweep`, its squad of 3 steps ashore and its plan holds at most 6 hiding places to comb, all scrub or mangrove

#### Scenario: Solo on a coast cay with two boats
- **GIVEN** a run with exactly 1 player, offline, on a coast cay whose roll gave two boats
- **WHEN** the island is set up
- **THEN** both boats are the island's own and each will sweep once

#### Scenario: Four players on the sandbar
- **GIVEN** four living, connected players on the sandbar, which therefore has three boats, and a stay past the second threshold
- **WHEN** the vigilance has reached the sweep level and every boat has come round its lap
- **THEN** only the first boat, the sandbar's own, has swept; the two extra boats patrolled the whole time and never landed a squad with cause `sweep`

### Requirement: Telling the player the watch has tightened
The first time a boat is in sight at a higher level, on a quiet pass (its own last call has been up for its reading time, it is not alerted, its people are not ashore, and no boat of the island has said in the last 20 s that all is quiet), its loudhailer SHALL call one of that level's lines (formal Spanish, an official notice): the plain one of `vigil_lines_es` or `vigil_lines_en`, or another way of `vigil_more_es` or `vigil_more_en` (The loudhailer in other words). Each says what the level brings: every line of the second level announces the search of the coast its sweep makes, and no line claims that every departure will be stopped. When a boat lands its squad for that sweep before the level has been called, it SHALL call the level's line in place of the sweep's own, so the search is announced before it and never after. Of several boats one calls a level: the next to come into sight at it SHALL wait until that call has been read and then call that it is the same («¡Lo mismo que dijo la otra lancha!», `vigil_echo_es` and `vigil_echo_en` of the patrol data), once an island, and only while that call is the other boat's last word and less than 15 s old; otherwise, and for any other boat, the level counts as called and nothing is said. The horizon chip SHALL show one lit pip per level under it, as the landing warning's pips. Both read only synced state and never change the simulation.

#### Scenario: The line and the pips
- **GIVEN** a solo player and a boat out of sight when the vigilance reaches 1
- **WHEN** the boat comes into sight, and later is on the horizon at level 2
- **THEN** a level 1 line is shown once when it comes into sight, and the horizon chip shows two lit pips

#### Scenario: The second level says the search
- **GIVEN** the shipped patrol boat
- **WHEN** the lines of its second level are read
- **THEN** the plain one says "Se procederá a registrar la costa.", the others tell of that search too, and none speaks of departures

#### Scenario: Solo, the call before it is read
- **GIVEN** a solo player reading a boat's call to halt
- **WHEN** the vigilance rises to 1 with the boat in sight
- **THEN** the halt stays up for its time, and the level's line is called once the boat is on its way again, 20 s after it said that all is quiet

#### Scenario: Solo, the search is announced before it
- **GIVEN** a solo player with a boat on its lap in sight as the vigilance reaches 2
- **WHEN** it docks for its sweep at once
- **THEN** its loudhailer calls a level 2 line, that the shore will be searched, and nothing announces a search once the squad is back

#### Scenario: Solo, two boats
- **GIVEN** a solo player in sight of two boats as the vigilance reaches 1, and later 2
- **WHEN** both have called
- **THEN** one called level 1's line and the other, right after it, that it is the same; and at level 2 one calls and the other says nothing

#### Scenario: Solo, the other boat comes a minute later
- **GIVEN** a solo player who read level 1's line from one boat a minute ago
- **WHEN** a second boat comes into sight at level 1
- **THEN** it says nothing, and the level counts as called

### Requirement: Vigilance on every peer
A client SHALL derive a boat's period and searchlight reach from its synced `vigilance` and its PatrolData, so its launch warning, its drawn cone and its loop clock agree with the host's. A client never decides the level.

#### Scenario: Host and client
- **GIVEN** a host and one client on the sandbar, the host's party past the second threshold
- **WHEN** the host's boat reaches vigilance 2
- **THEN** the client's copy shows vigilance 2, the same period as the host's and a 14-tile reach

### Requirement: A companion who hides the party
The spot meter's Stealth bonus SHALL add the PATROL_SPOT_TIME modifiers of the living companions whose skill range reaches the player (the best one each), on the host when the meters step and on every peer for the player's spot eye. El Chino adds 1.5 seconds within 6 tiles, so a patrol's 2-second spot takes 3.5 seconds beside him. A dead companion, or one out of range, adds nothing.

#### Scenario: Lit beside him
- **GIVEN** one offline player lit by a patrol's cone with El Chino a tile away
- **WHEN** two seconds pass
- **THEN** they are not spotted yet, and are spotted after three and a half

### Requirement: A fire of the island left behind is no smoke
When the party travels, a fire that burned on the island left behind SHALL be no smoke for the next island's patrol boats and no firelight for its creatures, from the first frame the next island steps, even while the old island's structures are still being freed. A fire on the island the party stands on SHALL be seen as before. With exactly 1 player, offline, a fire lit and then freed with its island is no smoke source.

#### Scenario: A lone player's fire freed with its island
- **GIVEN** one offline player whose lit fire is a smoke source and lights the creatures' world
- **WHEN** the fire, or what it stands on, is queued for deletion with the island
- **THEN** it is neither a smoke source nor a lit fire

#### Scenario: The next island's launch at the landing
- **GIVEN** a party that called Ramón's boat at night with a fire on the sandbar's shore
- **WHEN** they land on the coast cay and its launch takes its first look for smoke
- **THEN** it sees none, lands no squad on smoke, and the landing grace holds

### Requirement: A set piece that reports the party
A set piece's `ALERT_PATROL` effect SHALL bring the patrol sooner by the informer's means: every patrol boat of the island that is away comes to the start of its approach now, and an island whose patrol roll left it without a boat gets the boats its own patrol rule names. From there the patrol's own loop, light, triggers and squad do the rest. Every player on the island reads that someone reported them. One player offline: the same.

#### Scenario: Reported on an empty cay
- **GIVEN** a solo run on a village whose patrol roll left it no boat, the dice set so the wall's report fires
- **WHEN** the player knocks the living-room raft's wall down
- **THEN** the island has the boats of its patrol rule at the start of their approach, and the report line shows

#### Scenario: The wall's noise is an ordinary noise
- **GIVEN** a boat in sight 15 tiles from the house
- **WHEN** the wall comes down
- **THEN** the boat raises a noise alert at the house

### Requirement: The patrol stands off after a capture
After a whole-party capture's outcome, the patrol boats SHALL stay in port for their patrol's `capture_standoff_s` (the patrol boat: 300 s): on the island a restart or a release lands the party on, from its landing; on the island A second capture on one visit sets the party down on, from the scene's end. While a patrol is in port none of its boats is on the island, so nothing laps, shines a light, lands a squad or sees a launch, by day or night. When the time is up each boat comes onto the island as on a fresh island, its horizon warning first: boats held from the island's start roll their chance and count from the patrol's own stream then, so the same boats come as would have; boats that left come back as many as they were. A patrol with no stand-off (0) is never held. The same holds with 1 player.

#### Scenario: Solo restart with the boat in port
- **GIVEN** a 1-player run on the sandbar, captured with the check failing
- **WHEN** the player lands on the sandbar again
- **THEN** no patrol boat is on the island and a launch by day is not seen; 300 s later the boat comes onto the island with its horizon warning, and by day it sees a launch again

#### Scenario: Released onward, the next cay's boats are in port
- **GIVEN** a 1-player run captured on the sandbar with the check passing
- **WHEN** the player lands on the coast cay
- **THEN** none of the coast cay's patrol boats is there until its stand-off ends

#### Scenario: Called while in port
- **GIVEN** one offline player on an island whose patrol is in port
- **WHEN** an informer or a set piece calls the patrol
- **THEN** no boat comes and the time left in port does not change

### Requirement: A second capture on one visit
On an island visit that a whole-party capture began and no crossing has left since (the host's run flag `ya_hay_acta`, set when a capture moves the party and cleared when a crossing ends or lands it), a whole-party capture whose check fails SHALL set the party down where it was caught: `la_captura` plays its staying outcome (Rodríguez won't sign two actas so close together), the fire sources are taken as on a return, and every living player stands on the island's landing cells, held no longer, with the island as it is (no island is loaded: its raft site, fires and pick-ups stay). It counts no island and sets `captura_previa`. The scene's end leaves nobody held at any moment, so no travel and no landing follows it. Every peer sets the same players down on the same cells. The same holds with 1 player.

#### Scenario: Solo, caught twice on the sandbar
- **GIVEN** a 1-player run restarted on the sandbar by a capture, with driftwood put into the raft site, the boat back from port, and the player carrying a lighter and 3 rope with morale 40
- **WHEN** a soldier captures the player on that visit
- **THEN** the staying outcome plays, the player stands on the sandbar's first landing cell holding the 3 rope without the lighter, the raft site still holds the driftwood, the island is the same one, and the boat is in port for 300 s

#### Scenario: A crossing closes the acta
- **GIVEN** a 1-player run restarted on the sandbar by a capture, which then crosses to the coast cay
- **WHEN** a soldier captures the player there with the check failing
- **THEN** the player restarts the sandbar as before

#### Scenario: Both peers set down
- **GIVEN** a host and a client restarted on the sandbar by a capture
- **WHEN** both are captured again on that visit and the check fails
- **THEN** on both peers both players stand on their landing cells in play, the scene has ended, and neither peer loads an island

### Requirement: The guard's lessons tell the real rules
The patrol boat's first-sighting line SHALL teach what the boat watches by day: the water and smoke ("La lancha. De día vigila el agua: ni nades ni hagas humo."), never to crouch. The shore soldier's hint SHALL say that he outruns a run and follows tracks, and how to lose him: out of sight, into the water or far away before hiding. Both stay true to the data: a test holds the soldier's chase speed above the player's run. Solo and co-op read the same lines.

#### Scenario: The boat's first lesson
- **GIVEN** a solo player, offline, who has never seen the patrol boat
- **WHEN** it first comes within sight
- **THEN** the bubble reads "La lancha. De día vigila el agua: ni nades ni hagas humo."

#### Scenario: The soldier's hint
- **GIVEN** the shipped shore soldier and patrol boat
- **WHEN** the soldier's hint is read
- **THEN** it begins "No le ganas corriendo" and names the tracks, and the soldier's chase speed (6.5 tiles/s) is above the run (6)

### Requirement: A boat that passes by loops with the day
A patrol whose data marks it as passing by (`passes_by`) SHALL loop with the day instead of its own period. Its loop lasts one day (720 s) whatever the Experiencia level, and its clock is the time since its pass hour (`pass_at_s` seconds after dawn). From that hour it is on the horizon for its warning, then makes one lap in sight, then stays out of sight until the same hour the next day. When the island is entered, or a squall that kept it in port lifts, during its lap, it stays out of sight until that lap would have ended, so it never comes into sight without its warning. While out of sight it SHALL see no launch at any hour. With exactly 1 player nothing differs.

#### Scenario: Away all day, on the horizon at its hour
- **GIVEN** a boat that passes by at dawn (`pass_at_s` 0) with a 15 s warning and a 45 s lap
- **WHEN** the day's clock reads 14:00, then 06:00, then 06:00 and 20 s, then 08:00
- **THEN** it is out of sight, then on the horizon, then on its lap, then out of sight again, and the next horizon warning comes at the next 06:00

#### Scenario: Landing in the middle of a pass
- **GIVEN** a party that lands while the boat's pass is under way
- **WHEN** the rest of that pass's time runs
- **THEN** the boat stays out of sight, and it comes onto the horizon at the next pass hour

#### Scenario: Away, it sees no launch
- **GIVEN** a solo run at 14:00 on an island whose only boat passes by and is out of sight
- **WHEN** the player asks to launch the built raft
- **THEN** the launch is not seen

### Requirement: A boat that passes by never stops
A boat that passes by SHALL never alert. A spot of a player, a swimmer seen in the water, smoke, a noise or a seen launch is a report: the boat stays on its lap, with no lock, search, chase, dock or squad. At most once a pass, a report moves the boat's alert serial (its loudhailer calls one of its give-up lines) and sets the run flag its data names (`report_flag`) on the host, so every peer reads the flag's line once. In sight it sees a launch as any patrol boat does, and its searchlight is on in the phases its data lists.

#### Scenario: Seen, it goes on
- **GIVEN** a boat on its lap and a player who is not hidden in its beam
- **WHEN** the player's spot meter fills
- **THEN** the boat is still on its lap with nobody locked, its alert serial moved by one, and the run flag of its report is set

#### Scenario: One report a pass
- **GIVEN** a boat that already reported a player in this pass
- **WHEN** it sees a swimmer and then smoke during the same pass
- **THEN** its alert serial does not move again, and on its next pass a new sighting is reported again

### Requirement: The six o'clock launch
Every lighthouse key, standard or dark, SHALL have one boat that passes by: `lancha_de_las_seis`, drawn and heard as the patrol boat, whatever the party's size. It passes at dawn (06:00) and is on the horizon for 15 s. It then makes a 45 s lap 4 tiles off the island, with its searchlight on at dawn (60° wide, 10 tiles long, sweeping over 120°). On its lap it sees a swimmer within 6 tiles and, as dawn counts as night for smoke, a fire within 2 tiles of the sea that is under no roof. Its report sets `lancha_seis_aviso`. It has no squad, no chase, no vigilance and no stand-off, and does not fall for flares. A player under a roof, or crouched in the scrub, is hidden from it as from any patrol. No other island has it, and every other island's patrol boats are as before.

#### Scenario: Solo, the pass at dawn
- **GIVEN** exactly one offline player on a lighthouse key at 05:50
- **WHEN** the clock passes 06:00
- **THEN** the six o'clock launch shows on the horizon, then laps the island with its light on, and is out of sight again by 08:00

#### Scenario: Solo, seen on the beach
- **GIVEN** exactly one offline player standing on the beach at dawn in the launch's beam, not hidden
- **WHEN** the beam stays on them for 2 s
- **THEN** the launch calls its report on the loudhailer and goes on round the island, and the player reads the line of `lancha_seis_aviso`

#### Scenario: Solo, under the keeper's roof
- **GIVEN** exactly one offline player under the keeper's house roof at dawn
- **WHEN** the launch's beam passes over the house
- **THEN** nothing is reported and the run flag stays unset

#### Scenario: Every peer sees it pass
- **GIVEN** a host and a client on a lighthouse key at dawn
- **WHEN** the launch makes its pass and reports the host's player
- **THEN** the client sees the boat on its lap where the host's is, and reads the report's line once

### Requirement: The guard sees the cliff fire
The coast guard SHALL see a beacon (escape-routes "The cliff fire calls the fishing boat") once beacons have burned 20 s of the night in all on an island. Night seconds count while at least one burns, and a beacon put out keeps its seconds. The host then sets the run flag `candela_farallon_vista`, once a stay; every player reads its line once. The party's next launch SHALL meet the cutter as after a passing boat's report, and spend the flag. Solo: the one player reads it and meets the cutter.

#### Scenario: Solo, burned into the night
- **GIVEN** exactly one offline player on a rocky key with a beacon lit at 19:50
- **WHEN** the clock reaches 20:40, twenty seconds into the night
- **THEN** the run flag `candela_farallon_vista` is set, the player reads "Esa candela en el farallón se ve desde Cayo Hueso…" once, and their next launch meets the cutter and clears the flag

#### Scenario: Hailed before the guard sees it
- **GIVEN** the same player with a beacon lit at 19:50
- **WHEN** they hail the fishing boat at 20:15 and it carries them off
- **THEN** no flag is set and the crossing has no cutter its act does not list

#### Scenario: A beacon by day
- **GIVEN** a beacon burning from 08:00 to 18:00
- **WHEN** the day ends
- **THEN** no flag is set

#### Scenario: Put out and lit again
- **GIVEN** a beacon that burned 15 s of the night and was put out
- **WHEN** another beacon burns 5 s more of the same night
- **THEN** the flag is set

### Requirement: The guard busy at someone else's fire
While the squad of a boat that docked for someone else's signal fire (island-generation "Someone else's signal fire": the boat raised its alert for that fire's smoke) is out, from the dock (rowing in, searching, rowing out) until the dinghy has been back aboard for 20 s (data) with no squad ashore for that fire, the guard SHALL watch the point and not the sea: no boat of the island sees a launch at a point more than 12 tiles (data) from the fire, by day or by night, whatever "Launch in view" says. A launch within 12 tiles of the fire is seen as that rule says. It holds whether the fire still burns or not once the boat has docked for it, and ends once, 20 s after the last squad is back aboard, so that two boats at one fire never open and shut it by turns; a squad out for any other cause opens no window by this rule ("The guard drawn by your own fire" has its own for the players' smoke and noise). The launch prompt's warning, the objective row and the stay clock read the same rule. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie te ve zarpar.») and when it ends («En la lancha ya miran el mar otra vez: se acabó la distracción.»). A boat that docks while the line that told the player of the fire is still on their screen SHALL have the two said as one, which keeps where the fire is and that it is somebody else's («¡Candela pa'l norte! Es ajena, y la guardia ya va pa'llá. Mientras busca, nadie te ve zarpar.»). While a squall keeps the patrol in port or fog blinds it, neither is said ("Nobody watches the sea in a squall or in fog"). The soldiers ashore are not blinded: they see, chase and capture by their own rules, and the boat's own light and water rule are as they were. A fire still burning when the squad has gone is smoke again on the boat's next lap, as any fire is, and a new dock for it opens a new window. Solo: the lone player launches alone in the window by the same rule.

#### Scenario: Solo launch while they search the point
- **GIVEN** a 1-player run, offline, on the coast cay at 14:00 in calm weather, a built raft 40 tiles from the signal fire, and a patrol boat docked for the fire with its squad ashore
- **WHEN** the player asks to launch the raft
- **THEN** the launch is not seen and the raft route starts

#### Scenario: Too near the fire
- **GIVEN** the same run with the raft 8 tiles from the fire
- **WHEN** the player asks to launch
- **THEN** the launch is seen as "Launch in view" says

#### Scenario: The squad back aboard
- **GIVEN** the same run 20 s after the squad's dinghy is back aboard the boat
- **WHEN** the player asks to launch at 14:00
- **THEN** the launch is seen, and the player has read that the guard watches the sea again

#### Scenario: Another cause opens nothing
- **GIVEN** the same island with the signal fire burning and a boat docked for a launch it saw
- **WHEN** the player asks to launch 40 tiles from the signal fire
- **THEN** the launch is seen

#### Scenario: Solo, two boats at one fire
- **GIVEN** the same run with a second boat that docks for the fire 5 s after the first one's squad is back aboard
- **WHEN** the second squad searches and leaves
- **THEN** the player reads once that the guard comes and once that it watches the sea again, 20 s after the second squad is aboard

### Requirement: A boat whose dinghy was stolen
When players steal a squad's dinghy (escape-routes "Steal the guard's dinghy"), the host SHALL leave its boat without it for the rest of the stay: the boat's synced `dinghy_stolen` is set, so no peer draws that dinghy again; its squad, if still searching, heads back to the landing at once with its leaving call; once every soldier is back there they go aboard with no row (the soldiers leave the island as at any row-out, and a captive still sitting on the landing is taken as at any row-out), and the boat resumes its lap where it stopped. Until the island is left, that boat SHALL land no squad again: an alert on land, smoke, a seen launch or the vigilance's sweep does not dock it (its light, its chase at sea and its other boats' squads are unchanged). Solo: the same with the one player gone in the dinghy, or still on the island.

#### Scenario: The squad comes back to nothing
- **GIVEN** a host and a client, the client's player gone in the stolen dinghy and the host's player still on the island, the squad searching inland
- **WHEN** the dinghy leaves
- **THEN** the squad heads back to the landing, no peer draws the dinghy, and once the soldiers are back they are gone and the boat is on its lap

#### Scenario: No second landing
- **GIVEN** a boat whose dinghy was stolen this stay, back on its lap, and a fire lit within its smoke distance
- **WHEN** it sees the smoke
- **THEN** it alerts but docks no squad

#### Scenario: Solo, nobody left behind
- **GIVEN** one offline player who stole the dinghy
- **WHEN** the dinghy leaves
- **THEN** the boat's dinghy is stolen and its squad heads back, and the island is left as after any route

### Requirement: Rodríguez remembers the dinghy
In every capture scene of a run that stole a dinghy (the run flag `set_piece:patrol_dinghy:robada`), Rodríguez SHALL open with the dinghy instead of the first or second-capture opening, in the singular or the plural as any line: «¿Lo de la chalupa no fuiste tú? Esa chalupa 'taba a mi nombre. Todavía 'toy llenando el informe.», with the act's formal note «Se hace constar la sustracción de una embarcación auxiliar propiedad del Estado.» A persuasion check that passes SHALL then not release the party: the pleading player's plea is shown, and Rodríguez answers «Muy bonito to' lo que dices, pero la chalupa no me la devuelve nadie. Pa'trás, pa'l cayo de antes.» and the scene ends as a failed check does (the return to the previous island, the confiscation); a party that crossed in the almendrón gets the car variant instead, as a failed check does. The scene's other ways out are unchanged and still release the party: Marisol's opening, a second acta on one visit, and Caridad's letter (el-trato), which now also plays for a party whose plea the dinghy spoiled. Solo: one player hears it in the singular.

#### Scenario: Solo, remembered
- **GIVEN** a solo player with no background in a run that stole a dinghy
- **WHEN** they are captured
- **THEN** the scene opens with the dinghy line in the singular and ends with the return to the previous island

#### Scenario: No plea after the dinghy
- **GIVEN** a solo Médico with morale 70 in a run that stole a dinghy
- **WHEN** they are captured
- **THEN** the Médico's plea is shown, Rodríguez refuses it with the dinghy, and the player restarts the previous island

#### Scenario: The letter still holds
- **GIVEN** a solo Médico with morale 70 carrying Caridad's letter, in a run that stole a dinghy, the letter's deal unspent
- **WHEN** they are captured
- **THEN** Rodríguez lets them go for the letter

#### Scenario: A second acta still holds
- **GIVEN** a solo Médico with morale 70 in a run that stole a dinghy, restarted on an island by a capture with no crossing since
- **WHEN** they are captured again there
- **THEN** the staying outcome plays (Rodríguez will not sign two actas so close together) and the player stands on that island in play

### Requirement: A boat at anchor
A patrol boat SHALL have an `ANCHORED` state (appended to its states), in sight and not an alert. Anchored, the boat holds its place and facing, its loop clock does not run, it starts no sweep and it keeps no water watch; its light follows its phases as ever. Smoke, noise, a seen launch and its crew's alarm SHALL first weigh the anchor (the boat back on its lap at its stopped clock, its crew aboard at once) and then be answered exactly as on the lap. A squall sends it to port as from any state. When the anchor is weighed with no alert, the boat resumes its lap where it stopped. The danger music reads an anchored boat as one on its lap; its motor's swell is silent. Solo: the same.

#### Scenario: The clock stands still
- **GIVEN** a boat anchored at lap time 40 s
- **WHEN** 60 s pass with nothing waking it
- **THEN** it has not moved and, weighed at dusk, it resumes its lap at lap time 40 s

#### Scenario: A launch wakes it
- **GIVEN** an anchored boat and a player who launches a raft from its island by day
- **WHEN** the launch is seen
- **THEN** the boat is no longer anchored and answers the launch as a boat on its lap does

#### Scenario: No water watch
- **GIVEN** an anchored boat and a swimmer in deep water 3 tiles from it, more than 3.5 tiles from every swimmer of its crew
- **WHEN** a step passes
- **THEN** the boat does not spot them

### Requirement: The crew in the water sees
While the boat is anchored, its crew (its squad's size) SHALL swim in circles round it as the host laid them (island-generation "The patrol that stops"). Every step, the host SHALL treat as seen every living player on the island who is not a captive, not hidden (not crouched in cover, not under water) and within 3.5 tiles of a swimmer. The first player seen ends the anchor (the crew aboard at once) and is spotted by the boat with cause `crew`, answered as any spot: a swimmer in deep water is chased and hauled, a player ashore brings the squad or the lock. Every player on the island reads the swimmer's shout «¡Capitán, hay un elemento en la zona!», which holds for whoever was seen, in the water or on the beach. The crew sees nothing more once the anchor is over. Solo: the one player can be seen the same way.

#### Scenario: Solo, seen at the stern
- **GIVEN** one offline player swimming at the surface 1 tile from a swimmer of the anchored boat
- **WHEN** a step passes
- **THEN** the anchor is over, the boat chases them and they read the shout

#### Scenario: Under water, unseen
- **GIVEN** a player diving 1 tile from a swimmer
- **WHEN** a step passes
- **THEN** they are not seen and the boat stays anchored

#### Scenario: Hidden ashore
- **GIVEN** a player crouched in cover on the beach 2 tiles from a swimmer
- **WHEN** a step passes
- **THEN** they are not seen

### Requirement: The lap ignores the tide
A patrol boat's loop SHALL be worked out from the island's ground as built, whatever the tide is at the time, on every peer and offline with 1 player.

#### Scenario: Low and high tide
- **WHEN** a loop is built from the ground with the tide in, and again from the same ground with the tide out
- **THEN** both are the loop of the ground as built

#### Scenario: Peers that arrived at different tides
- **WHEN** a client lands on the mangrove with the host, the tide turns, and another player joins
- **THEN** each patrol boat has the same loop on all three

### Requirement: Smoulder dice from the seed on every island
The lights' keeper SHALL stay in the session when the party travels, drop the last island's lights and smoke, and roll the new island's smouldering scrub from the run's seed and the island's number.

#### Scenario: One player travels
- **WHEN** 1 player with a flare burning travels to the second island
- **THEN** the same keeper stands in the session with no flare, and its dice are seeded from the run's seed and island 2

### Requirement: Steps by ground
The local player SHALL hear their own steps on land, loud enough to be heard over the island's beds, and each ground SHALL have its own: sand, rock, brush and leaf litter, mangrove mud, the wet reef flat, planks and steel. One foot follows the other, the second a little softer and lower. A crouched or crawling step is the softest and a running one the loudest. The ground is the live one, tide included. The sound, the level and the map from ground to sound are data; a ground with none plays the sand's. Nothing is written to the body or the session. One offline player gets it unchanged.

#### Scenario: Solo walks from the beach to the mangrove
- **GIVEN** one offline player
- **WHEN** they walk two tiles on each of sand, rock, brush, mud, reef flat, planks and steel
- **THEN** one step plays a stride, both feet with the same sound, and the seven grounds have seven different sounds

#### Scenario: The gait sets the level
- **GIVEN** the same player on rock
- **WHEN** they crouch, walk and run
- **THEN** each is louder than the one before, all are under the level of a movement the patrol answers, and no ripple is drawn

### Requirement: A patrol on duty by phase
A patrol whose data names active phases SHALL be on duty only in those phases. Off duty it is in port, as in a squall: out of sight, with no light, dropping any chase, seeing no launch, giving no motor cue; coming back on duty it starts its loop with its horizon warning. Tania's forecast times only patrols with no active phases. A patrol with its own dice stream rolls its chance, count and spots from the run seed, the island and the stream's name, so it never changes the rolls of the island's other patrols. The same holds with 1 player.

#### Scenario: Off duty at night
- **GIVEN** a 1-player run on the coast cay at night with a jet-ski
- **WHEN** a whole loop runs with the player swimming on its loop
- **THEN** the jet-ski is never in sight and the player is never spotted

#### Scenario: Own dice
- **GIVEN** a run seed and the coast cay
- **WHEN** the jet-ski's stream and the island's patrol stream are drawn
- **THEN** the jet-ski's draws are the same each time for that seed and island, and apart from the launch's

### Requirement: The jet-ski patrol
The coast chain SHALL have the jet-ski patrol (`jet_ski`, "La moto") on 60 % of islands, by day only: speed 8 tiles/s, a 90 s loop (10 s on the horizon, a 40 s lap 3 tiles off the hull), no searchlight and no squad. In sight, it spots a swimmer in open water within 10 tiles and chases them at its own speed; reaching them it hauls them aboard, which is a capture (`la_captura` with Rodríguez). A swimmer who dives breaks the chase into a search. A player on land is never spotted by it. (Implements docs/BESTIARY.md #34.)

#### Scenario: Solo swimmer hauled
- **GIVEN** a 1-player run on the coast cay at midday with the jet-ski on its lap
- **WHEN** the player swims in open water 7 tiles from it
- **THEN** it spots the player at once, chases, and hauls the player aboard as a captive

#### Scenario: Solo diver gets away
- **GIVEN** a 1-player run on the coast cay by day, the jet-ski chasing the swimming player
- **WHEN** the player dives
- **THEN** the chase breaks into a search and the player is not hauled

#### Scenario: Solo on the beach
- **GIVEN** a 1-player run on the coast cay by day
- **WHEN** the player stands on the beach nearest the jet-ski for a whole loop
- **THEN** the player is never spotted and the jet-ski never lights a beam

### Requirement: The boat's first lesson by night
When a player first sees the patrol boat at night, the line SHALL be about its light and what answers it, a roof and no fire: "La lancha, con su foco. Métete bajo techo y apaga la candela." By day it stays the line about the water and smoke. Solo and co-op read the same lines.

#### Scenario: First seen in the dark
- **GIVEN** a solo player, offline, who has never seen the patrol boat
- **WHEN** it first comes into view at night
- **THEN** the bubble reads "La lancha, con su foco. Métete bajo techo y apaga la candela."

### Requirement: The loudhailer in other words
The coast guard SHALL have several ways to say each thing it calls out on an island: at least three for each cause of an alert, each level of the watch, giving up, landing, spotting a player and leaving, and as many for the jet ski and the launch that passes by. The first is the plain one. Each player's own game SHALL show the first way they have not read, in this run or an earlier one of their profile, and once all were read, the one read longest ago; two players side by side MAY read different ways of one call. A call to a player who is away from the island is not read and SHALL NOT count.

Every way SHALL name what it is about (the smoke, the swimmer, the search of the coast), be in Spanish and English and fit the call window's three rows. On duty they speak formal Spanish; the jet ski's crew talk Cuban. A boat that ends an alert with a player it caught in its dinghy or aboard SHALL call lines of its own for that, never one that says nobody was there. Words only: what the coast guard sees and does, and when it calls, stay the same, and nothing more is sent. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the first smoke and the second
- **GIVEN** a lone player on the first run of their profile, whose fire a boat sees twice
- **WHEN** it calls out each time
- **THEN** the first call is the plain one, and the second speaks of the smoke in other words

#### Scenario: Solo, the next run
- **GIVEN** that player on their next run
- **WHEN** a boat sees their smoke
- **THEN** it says it in a way they have not read yet

#### Scenario: Two players
- **GIVEN** a player with ten runs behind them and a friend on their first
- **WHEN** a boat calls out about the same smoke
- **THEN** both windows open at once over the boat, the friend's with the plain line

#### Scenario: A friend is taken
- **GIVEN** two players, one of them in the squad's dinghy when it rows back to its boat
- **WHEN** the boat goes on its way and calls out
- **THEN** the other player reads that somebody was arrested, and not that the sector is clear

#### Scenario: Nobody there to read it
- **GIVEN** a player who has left the island
- **WHEN** a boat calls out on it
- **THEN** they are shown nothing, and that way still waits for them

### Requirement: A capture told in other words
A capture scene SHALL not repeat itself while it has other words. Entries of one part of a scene with the same priority and the same conditions are ways to say the same, and the host SHALL play the way its player has not heard, in this run or in an earlier one, in the file's order; when all were heard, the one heard longest ago. A run left for later remembers what its captures said. Every peer reads the way the host chose. A profile keeps the lines a capture said as it keeps those of the people ashore. The ways of a part SHALL lead to the same next part and have the same effects, so they never change what a capture takes, gives or decides; the report and how the party was found stay in formal Spanish in all of them. What happens once a run at the most (Marisol's plea, the stolen dinghy, Caridad's letter) and the first meeting have one way. With exactly 1 player, that player is the host's.

#### Scenario: Solo, caught again
- **GIVEN** a solo player captured for the first time on the sandbar and set down there again
- **WHEN** a soldier catches them twice more
- **THEN** the three reports are read in three different ways, and the third capture opens with a line the second did not say

#### Scenario: Solo, the next run
- **GIVEN** a solo player whose last run had one capture that sent them back
- **WHEN** they are captured and sent back in the next run
- **THEN** Rodríguez reads another report and sends them back in other words

#### Scenario: Solo, after a pause
- **GIVEN** a solo player who was captured, left the run for later and went on with it
- **WHEN** they are captured again
- **THEN** the report is read in the second way

#### Scenario: Together, the host's memory
- **GIVEN** a host who heard the first way of the report in an earlier run and a client who never did
- **WHEN** they are captured together
- **THEN** both read the second way at the same time

#### Scenario: Other words, the same outcome
- **GIVEN** a solo player with a lighter whose check fails
- **WHEN** they are sent back with the second or the third way
- **THEN** they lose the lighter and restart the previous island, as with the first

### Requirement: A captive is not chased

A patrol boat SHALL end its chase of a swimmer once they are captive, whoever captured them, and SHALL NOT start one on a captive. With one player offline a haul ends the only chase there is.

#### Scenario: Another boat hauls the swimmer first
- **GIVEN** two boats chasing one swimmer, with teammates free ashore
- **WHEN** the first boat hauls the swimmer aboard
- **THEN** the second ends its chase and does not haul them

#### Scenario: A captive in deep water
- **WHEN** a captive aboard one boat is within another boat's water spot
- **THEN** that boat starts no chase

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

### Requirement: A call waits for the picture
A call said while the shell's fade covers this peer's picture SHALL start its time when the picture is back, or 3 s after it was said, whichever comes first. A call said with a clear picture is timed as ever. Solo: the same.

#### Scenario: The greeting on the next shore
- **GIVEN** 1 player landing beside other balseros, with the picture still dark
- **WHEN** they call out and the picture comes back 2.3 s later
- **THEN** the call can be read for its whole 3 s

#### Scenario: Asleep
- **GIVEN** 1 player asleep, with the picture dark
- **WHEN** a call is said and 7 s go by
- **THEN** it is gone and waking shows no old call

### Requirement: Nobody watches the sea in a squall or in fog
When a squad drawn ashore goes back aboard while a squall keeps the patrol in port or fog blinds it, no notice SHALL say that the guard watches the sea again; nor, when a squad lands for the party's own smoke or noise beside the raft, that the raft is seen from there. It goes before what "The guard drawn by your own fire" says is read, and holds for the party's own smoke or noise and for someone else's signal fire, on every peer.

#### Scenario: Solo, a squall ends the lure
- **GIVEN** one offline player whose fire brought the squad ashore far from the raft
- **WHEN** a squall starts and the squad goes back
- **THEN** no boat sees a launch, and no line says that the guard is watching

#### Scenario: Solo, a fire by the raft in fog
- **GIVEN** one offline player with a built raft, in fog
- **WHEN** a squad lands for the smoke of a fire beside the raft
- **THEN** no line says that the raft can be seen, and in calm weather one does

### Requirement: Caught on the first cay
A whole-party capture on the first island of the journey whose check fails, on a visit that no capture began, SHALL play an outcome of its own in `la_captura`: Rodríguez finds no box for somebody caught before leaving and says that they go by the station and are left back on that same cay (the notice after it is the station's, with its bread), in the singular or the plural, in two ways that take turns as in "A capture told in other words". It has every effect of the plain return (the island restarts, the fire sources go, the station feeds them) and SHALL NOT name a cay before. A party that a cutter catches at sea after leaving the first island is not on it: the run flag `captura_en_el_mar`, which the host sets or clears as each capture scene begins, keeps the plain return for them. The pleas and the releases that can be heard on the first island SHALL NOT name a cay before either. Solo: one player hears it in the singular.

#### Scenario: Solo, caught before leaving
- **GIVEN** a lone offline player with no background on the first island
- **WHEN** a soldier captures them
- **THEN** Rodríguez says that they go by the station and that he leaves them back on that same cay, and the island restarts without their lighter

#### Scenario: Solo, on the second island
- **GIVEN** the same player on the second island
- **WHEN** a soldier captures them
- **THEN** they are sent back to the cay they came from, in the words that say so

#### Scenario: Caught on the water
- **GIVEN** a lone player whose raft left the first island and was caught by a cutter
- **WHEN** the scene plays with the check failing
- **THEN** they are sent back to the cay they came from

### Requirement: The act before the goodbye
In every outcome of `la_captura` that sends the party back (the plain one, the first cay's, the car's, the dinghy's and the spent favour's, in all their ways), the outcome's formal act SHALL be read before Rodríguez says that he is off to port, and that goodbye SHALL be the last line of the scene. An outcome that lets the party stay or go on keeps its act last. The same with 1 player.

#### Scenario: Solo, the last word
- **GIVEN** a lone offline player whose check fails
- **WHEN** the scene is played to its end
- **THEN** the act of the return is read next to last and the goodbye is the last line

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

### Requirement: The station's kitchen, in other words
What the station gave a player after a capture, the bread and the jabita ("Capture outcome"), SHALL be said in three ways each, at most two rows long. Each player SHALL read the first they never read in any run, the plain one first, and then the one read longest ago; so the cook knows them only from a second capture on. Every way of the jabita names what is in it, and what is given does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, caught three times
- **GIVEN** one offline player with a new profile, sent back by three captures
- **WHEN** they read what the station gave them each time
- **THEN** the three times it is said in other words, and the cook recognizes them from the second on

### Requirement: The same cause is called once
When a boat of the island has called out over its loudhailer a noise, a smoke or somebody in the water, no boat of the island SHALL call that same cause out again for 60 s: its light turns and it searches as before, and says nothing. An alert that nobody announced SHALL end with nothing said either. A boat SHALL NOT call that all is quiet while another boat of the island has its people ashore, rowing in or out, nor over a call of its own that has not been up for its reading time. A boat that passes by keeps its report, and one that leaves with somebody aboard calls that always. Words only. Solo the same.

#### Scenario: Solo, chopping wood
- **GIVEN** exactly one player, offline, whose axe a boat hears three times in a minute
- **WHEN** its light turns to them each time
- **THEN** the loudhailer names the noise once

#### Scenario: Solo, one swimmer and two boats
- **GIVEN** exactly one player, offline, swimming in sight of two boats
- **WHEN** both raise the alert in the same second
- **THEN** both lights turn to them, one boat calls it out, and the other says nothing, neither then nor when its alert ends

#### Scenario: Solo, an alert that ends at once
- **GIVEN** exactly one player, offline, reading a boat's call about a smoke
- **WHEN** that boat's alert ends before the call has been up for its reading time
- **THEN** the call stays up and nothing says that the sector is clear

#### Scenario: Solo, a boat goes and a squad stays
- **GIVEN** exactly one player, offline, with two boats, one of them with its squad ashore
- **WHEN** the other's alert ends
- **THEN** nothing says that the sector is clear

### Requirement: Only whoever is seen is spotted
A player SHALL be spotted only in a step in which something of the guard sees them and they are not hidden. When their time to be spotted gets shorter (they walk away from a companion who hides well) with the meter already past it, the meter SHALL go on draining and nobody is spotted until they are seen again. Solo the same.

#### Scenario: Solo, away from El Chino
- **GIVEN** exactly one player, offline, with the spot meter at 3 s beside El Chino, who makes the time longer
- **WHEN** they walk away from him in the dark
- **THEN** nobody spots them, and the meter goes down

### Requirement: Back aboard is read as back aboard
When the squad a lure drew is back on its boat, every player who read that the guard had gone ashore SHALL read that they are watching the sea again, also when that boat sends its squad on a sweep in the same instant, except in a squall or in fog, when none of these lines is said ("The guard drawn by your own fire"). That somebody was seen SHALL be read only when the boat's alert has another cause than a sweep. With exactly 1 player, offline, the same.

#### Scenario: Two friends and a sweep that was due
- **GIVEN** two friends who read that the guard went to look at their smoke, and a boat whose sweep is due
- **WHEN** the squad is back aboard and the sweep leaves at once
- **THEN** both read that the guard is back at sea, and neither that somebody was seen

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, in the same case
- **THEN** they read that the guard is back at sea

### Requirement: A party caught in two places
When the American cutter catches what was left of a party while others of it were held, tied up or down on the island, the scene on its deck SHALL say, in a line of Rodríguez's, that the rest are already on his boat and that all go to the same cay. A party caught together on the water hears nothing of it. With exactly 1 player nobody is caught apart.

#### Scenario: Yuni ashore, Papo at sea
- **GIVEN** Yuni rowed off by Rodríguez's squad and Papo alone on the raft
- **WHEN** the cutter rams Papo and the lieutenant's scene plays for both
- **THEN** Rodríguez says where Yuni was, before the scene ends

#### Scenario: Both on the raft
- **THEN** the scene plays as it did

### Requirement: The jet-ski says what it heard
When a noise brings the jet-ski patrol, its crew SHALL call out about the noise, unless one was called a moment ago ("The same cause is called once"), in at least three ways ("The loudhailer in other words"), and never that they saw somebody or that somebody is to come out of the water: they have seen nobody yet. The same with exactly 1 player, offline.

#### Scenario: Solo, chopping by the shore
- **GIVEN** exactly 1 player, offline, making noise ashore by day with the jet-ski in earshot
- **WHEN** it turns towards them
- **THEN** the crew asks who is making that racket

### Requirement: The arrest is seen to its end
While `la_captura` plays on an island, every peer SHALL go on drawing everybody whom it took out of play there. Whoever the guard caught is led on their rope to the dinghy, seated in it, rowed to the launch and seated on its deck; whoever was down or disconnected and is nobody's captive lies where they fell until the scene ends, and goes with the party as before. They are all out of play from the first frame as before: no meter, no AI, no save, no HUD and no count of who is alive or caught counts them, and nothing collides with them. Nothing speaks for them or names them where their body waits meanwhile: no spoken thought, no speech bubble, no name with its health strip and no arrow to them shows until they are in play again; what they say with the quick chat in the scene is read once, on its plate. The scene never waits for the row: a press hurries it on as before, and the pictures end with it. A friend whom a squad takes while the others play on SHALL be drawn in the dinghy until it is at the launch, and then on the launch's deck while it lies there, on every peer, however far behind the host's word that peer draws them; their own view turns to a teammate only then. When the guard sets a whole party down on the same island, the picture closes in the dark of a short fade and opens on the party standing on the landing beach.

#### Scenario: Solo, taken to the launch
- **GIVEN** exactly one offline player caught by a soldier on the cay
- **WHEN** the captain's scene plays and nothing is pressed
- **THEN** the player is drawn in every frame of it: walking on a rope to the dinghy, sitting in it, and sitting on the launch's deck, while `left_island` is true from the first

#### Scenario: Solo, hurried
- **GIVEN** exactly one offline player whose scene plays while they are still led over the sand
- **WHEN** they press through every line and say no
- **THEN** the scene ends as it does today and the party travels, with nobody left drawn on the beach behind it

#### Scenario: A friend is taken
- **GIVEN** a host who is free and a client whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** both peers see the client in the boat until it is at the launch, and the client's view turns to the host only after it, with a short fade

#### Scenario: The last one in, on their own screen
- **GIVEN** a client who is the last captive led to the dinghy, and whose screen still draws them a step from it when it pushes off
- **WHEN** the squad rows out
- **THEN** the client's screen shows them in the boat from that frame on, whichever side they came by

#### Scenario: A hurt friend leaves no name behind
- **GIVEN** a host who is free and a client with 70 health whom the squad has seated in its dinghy
- **WHEN** the squad rows out
- **THEN** the host sees the client's figure in the boat, and no name, no health strip, no bubble and no arrow on the beach

#### Scenario: Solo, a thirsty captive
- **GIVEN** exactly one offline player whose thirst falls under a step as they are caught
- **WHEN** the captain talks
- **THEN** no line of theirs shows over the beach

#### Scenario: Solo, set down a second time
- **GIVEN** exactly one offline player whom the captain lets go on the same island
- **WHEN** the scene ends
- **THEN** the picture goes dark, and opens on the player standing on the landing beach with nobody walking backwards through the bars

### Requirement: The launch waits for the scene
While `la_captura` plays before an island, the boat that has anybody it caught SHALL lie still where it is, on every peer's screen: its lap, its squall and its time to hand over a swimmer do not run, and it, its light and whoever sits on its deck do not move there. It has whoever its squad leads, seats or rows out, whoever it hauled aboard, and whoever it took before the scene, for as long as they sit on its deck: until it is out of sight or they are set ashore. Every other boat, and the squad's own row, goes on, and is seen to on every peer. After the scene its rules go on from where they stopped, and a boat that comes round again waits for nobody it took on an earlier lap. The solo rule is the same.

#### Scenario: Solo, a long scene
- **GIVEN** exactly one offline player caught, a launch docked with 5 s of its lap left, and a scene that lasts 60 s
- **WHEN** the scene is read to its end without a press
- **THEN** the launch is still in sight at the end of it

#### Scenario: Solo, no scene
- **GIVEN** exactly one offline player who gets away
- **WHEN** nothing is played
- **THEN** the launch sails on with its lap as before

#### Scenario: A guest reads slowly
- **GIVEN** a host and a client, both caught and sat on the launch's deck
- **WHEN** the scene goes on for a minute
- **THEN** on both screens the launch lies at the same place all the while, with both of them on its deck, and its light does not go round

#### Scenario: A friend taken before
- **GIVEN** a host and a client, the client rowed out to the launch, or hauled out of the water by it, while the host was free, and the launch on its lap with them on its deck
- **WHEN** the host goes down or dies, and the captain's scene plays
- **THEN** the launch lies where it is till the scene ends, in a squall too

#### Scenario: Another boat
- **GIVEN** a scene about one of an island's two launches
- **WHEN** the other is on its lap
- **THEN** it sails on, and a client sees it where the host has it

### Requirement: Whoever the squad took is in its boat for every peer
A peer that joins, or comes back, while the guard has somebody SHALL see them where the others do, from the first pictures in which it draws the boat: seated in the dinghy that is on its way out, or on the launch's deck, captives of the scene that plays and friends taken while the others play on alike. Nobody SHALL be left standing on the landing meanwhile, or be shown in a boat other than the one whose squad set them down there. Where players stole the dinghy, and the squad goes aboard with no row, the captives of the scene sit on the deck as well. Two things a joiner is not told and does not see: whoever is only down in the scene, and a swimmer handed over before it joined. Nothing new is sent. Alone and offline nobody joins, and the lone captive is seated by their own peer as before.

#### Scenario: Joining while they are rowed
- **GIVEN** a host alone, caught, whose scene plays while the dinghy is half way to the launch
- **WHEN** a client joins
- **THEN** the client sees the host's figure sit in the dinghy, nobody on the landing, and then the figure climb over to the launch's deck

#### Scenario: Joining when they are aboard
- **GIVEN** the same scene, the captive on the launch's deck
- **WHEN** another client joins
- **THEN** it sees them sit there at once, and the launch lie still with them

#### Scenario: Joining while a friend is taken
- **GIVEN** a host who is free, a client whom the squad is rowing out, and no scene
- **WHEN** a third player joins
- **THEN** they see the client in the dinghy, then on the deck until the launch is out of sight, and on its next lap nobody

#### Scenario: Two launches off one beach
- **GIVEN** two launches whose squads have used the same landing, and a captive whom one of them rowed out
- **WHEN** a player joins
- **THEN** the captive sits on that one's deck, and nobody on the other's

#### Scenario: Solo, nobody joins
- **GIVEN** exactly one offline player, caught
- **WHEN** the squad rows out with them
- **THEN** they sit in the dinghy and then on the deck, one figure in one boat
