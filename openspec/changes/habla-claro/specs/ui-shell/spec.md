## ADDED Requirements

### Requirement: An order says who and what
A line that tells the player what to do SHALL name the action with its verb, and in English SHALL name whom it falls on when that is the player ("Tie yourself down"). In English a thing the player looks for, carries or makes SHALL have the name the bag or the goal gives it: what holds water is a jug. A word that stays in Spanish SHALL carry its meaning beside it the first place a player has to act on it, and an ending's Spanish name its meaning in brackets. Solo: the same words, offline.

#### Scenario: Solo, the squall's order in English
- **GIVEN** one offline player on a raft at sea, in English
- **WHEN** a squall is about to land on them
- **THEN** the line reads "Tie yourself down, here it comes!", and the prompt at the ropes "Tie yourself down"

#### Scenario: The boat that gives a ride
- **GIVEN** any cay the fishing boat passes
- **WHEN** the player reads how to leave it, in Spanish or English
- **THEN** it tells them to light a fire, and to flash a mirror at noon

## MODIFIED Requirements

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

### Requirement: Objective waits for the dark
While the island's raft is built, a patrol boat is out on the island and the day phase is one in which that boat's searchlight is off (dawn, day, dusk), the objective row SHALL read "Espera la noche pa' zarpar" ("Wait for dark to set off"), unless a squall or a weather that blinds sight is falling. It matches island-pressure's launch rule (owner, 2026-11-23): by day the patrol sees every launch; a squall keeps it in port. Solo, offline, the same.

#### Scenario: A solo player builds by day
- **GIVEN** a solo player, offline, on the sandbar at 09:00 with the raft built and a patrol boat out
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Espera la noche pa' zarpar"

#### Scenario: Night or a squall opens the window
- **GIVEN** the same player and boat
- **WHEN** the phase turns to night, or a squall starts falling by day
- **THEN** the objective row reads "Zarpa pa'l próximo cayo"

#### Scenario: No boat, no wait
- **GIVEN** a solo player, offline, on an island with the raft built and no patrol boat out, at 09:00
- **WHEN** the HUD is drawn
- **THEN** the objective row reads the island's launch line

### Requirement: Spoken water know-how
A player SHALL say, in the meter lines' bubble, how to make water when they hold what it takes: thirsty (under 50) with a nailon and a plastic jug, no still standing on the island and one possible where they stand and now: ground the still's recipe takes, no tide that is covering the island, and sun for one (ashore and out of the water, by day, with no rain, fog or norte's grey sky, and no squall, hurricane or fog announced: what a still counts, its shade aside); thirsty within 3 tiles of a lit fire (the raft's stove aside) with a plastic jug and the pot (in the bag or standing on that fire); and in the squall's warning, ashore and out of the water, on ground that takes one, with a packed catcher (a tarp alone makes no catcher off the bench). All three SHALL wait while the player is off the island: none can be made at sea. A tip whose time has not come waits: it is not counted as said. Each is said once per island (the rain line once per warning), the still's in a run no more often than it has ways, and only when the player is free to speak, like the meter lines; a peer that does not know a teammate's bag does not say it for them.

#### Scenario: Solo, thirsty with the still's parts
- **GIVEN** a solo run, offline, with exactly 1 player on a reef carrying a nailon and a plastic jug, and no still on the island
- **WHEN** their thirst falls under 50
- **THEN** a still line shows over them once, and falling under 50 again on the same island says nothing more

#### Scenario: Solo, thirsty at sea
- **GIVEN** a solo player at sea on a raft carrying a nailon and a plastic jug
- **WHEN** their thirst falls under 50, and later they land still thirsty
- **THEN** no still line shows at sea, and it shows once on land

#### Scenario: Solo, on the steel of the buoy
- **GIVEN** exactly 1 player, offline, thirsty with a nailon and a plastic jug, on a deck where no still can be set up
- **WHEN** they step from the deck onto sand
- **THEN** no still line shows on the deck, and it shows on the sand

#### Scenario: Solo, thirsty in a squall
- **GIVEN** exactly 1 player, offline, on a reef with a nailon and a plastic jug, in the rain
- **WHEN** their thirst falls under 50, and later the sky clears
- **THEN** no still line shows while it rains, and it shows once it has stopped

#### Scenario: A still already up says nothing
- **GIVEN** the same player with a still standing on the island
- **WHEN** their thirst falls under 50
- **THEN** no still line shows

#### Scenario: The squall's warning with a kit
- **GIVEN** a solo player carrying a packed rain catcher
- **WHEN** the squall's warning starts
- **THEN** a rain line shows over them once

#### Scenario: Solo, thirsty at night
- **GIVEN** a solo run, offline, with exactly 1 player on a reef at night, thirsty, carrying a nailon and a plastic jug
- **WHEN** the night passes and the sun comes up on them still thirsty
- **THEN** no still line shows at night, and one shows in the morning

#### Scenario: Solo, not in the rain, in the water or at sea
- **GIVEN** the same player by day in a squall, in fog, under the norte's grey sky, swimming, or aboard the raft
- **WHEN** their thirst is under 50
- **THEN** no still line shows; in the water or aboard the raft a squall's warning with a packed catcher shows no rain line either

#### Scenario: Solo on the buoy
- **GIVEN** exactly 1 offline player on the steel buoy, thirsty, with a plastic sheet and a jug, by day
- **WHEN** any time passes
- **THEN** they never say how to set up a still

#### Scenario: Solo, bad weather on its way
- **GIVEN** the same player on sand, with a squall, a hurricane or a bank of fog announced
- **WHEN** it is called off
- **THEN** the still line shows then, and not before; a hurricane's warning with a packed catcher shows no rain line

### Requirement: A language changed during a run reaches the screen at once
When the language is changed from a run's pause menu, the HUD's lines, the selected item's line, the objective and every row of the pause menu, the skills' levels included, SHALL be in the new language at once, with no need to move, pick anything, open the menu again or close it: at sea the crossing's strip and its line too, the companions, the storm and a boss by name, the libreta's card with the pages that wait behind it, and the quick-chat wheel. Whatever people, boxes, trades, set pieces and the capture's scene say from then on SHALL be in the new language. What was already said (a notice, a bubble, a note), and a notice that already waits its turn on the row, SHALL keep the words it was written in. The same with exactly 1 player, offline.

#### Scenario: Solo, from Spanish to English
- **GIVEN** exactly one player offline with the pause menu open in Spanish
- **WHEN** they pick English in the settings
- **THEN** the menu's levels, the objective and the line of what is in their hand read in English

#### Scenario: Solo, at sea
- **GIVEN** exactly one player offline on a crossing, with "¡Amárrate, que ahí viene!" on the sea's row and the game paused
- **WHEN** they pick English in the settings
- **THEN** the row reads "Tie yourself down, here it comes!" with the menu still open

#### Scenario: Solo, on the first page
- **GIVEN** exactly one player offline on their first run, with the promise on the libreta's card and "Cómo se juega" waiting behind it
- **WHEN** they pick English in the settings
- **THEN** the promise reads in English at once, and the page after it is "How to play"

#### Scenario: Solo, Ramón afterwards
- **GIVEN** exactly one player offline who changed Spanish for English in the middle of a run
- **WHEN** they talk to Ramón
- **THEN** he answers in English, and what he trades is listed in English
