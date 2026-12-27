## ADDED Requirements

### Requirement: One sunstroke, told once
While a sunstroke lasts a player SHALL say no Calor step: it counts as said, and is armed again as any other once the Calor has gone back down. The stroke itself is said first, and the burn that came with it once it has passed (survival-meters "A burn is said"). Solo, offline, the same.

#### Scenario: Solo, the warning that came late
- **GIVEN** exactly one player, offline, whose Calor passed 75 while an earlier line of theirs held the turn
- **WHEN** the sunstroke strikes before that step is said
- **THEN** they say the stroke, and no Calor step while it lasts

#### Scenario: Solo, hot again
- **GIVEN** the same player, who cooled off to Calor 10
- **WHEN** their Calor passes 50 again
- **THEN** they say so

### Requirement: The visions' notice waits for the body
The notice that this peer's player sees things SHALL wait until what they are saying over their head was read, and then show for the row's own reading time. If the visions end first, it SHALL NOT show. The same with exactly 1 player, offline.

#### Scenario: Solo, visions from the sun
- **GIVEN** exactly one player, offline, whose sunstroke brings visions
- **WHEN** their body says the stroke
- **THEN** the notice row says nothing of the visions until that bubble is gone, and then says it for as long as it takes to read

#### Scenario: Solo, over before the bubble
- **GIVEN** the same player, whose visions end while the bubble is still up
- **WHEN** the bubble goes
- **THEN** the row says nothing of them

### Requirement: The body knows where the water is
While it rains a player SHALL say no Calor step. Ashore in the rain, thirst SHALL be said in words that ask for something to catch it with, a tarp or a rain catcher (sets `thirst_50_lloviendo`, `thirst_25_lloviendo`, `thirst_0_lloviendo`). At sea, where nothing can be drunk, rain or not, it SHALL be said in words that wait for the shore and name no well, tarp or catcher (`thirst_50_at_sea`, `thirst_25_at_sea`, `thirst_0_at_sea`). A burn told by day in the water of an island, wading too, SHALL be said in words for that (`burnt_in_water`); by day at sea, on a deck or in the water, in the sea's own (`burnt_at_sea`), whatever ground the island left behind had there; by night the night's words (`burnt_noche`) serve in both places. A speaker with their own set of lines keeps it. Solo, offline, the same.

#### Scenario: Solo, thirsty in a squall
- **GIVEN** exactly one player, offline, ashore in a squall
- **WHEN** their thirst falls below 50, below 25 and to 0
- **THEN** each time what they say names a tarp or a rain catcher

#### Scenario: Solo, a downpour is no oven
- **GIVEN** the same player, whose Calor stands at 80 when the squall falls
- **WHEN** it rains on them
- **THEN** they say nothing of the heat

#### Scenario: Solo, thirsty on the raft
- **GIVEN** exactly one player, offline, on a crossing in the rain
- **WHEN** their thirst reaches 0
- **THEN** what they say wants land, and no well and no rain catcher

#### Scenario: Solo, burnt on the raft
- **GIVEN** exactly one player, offline, dry on the deck of a raft that has left the island
- **WHEN** the sun burns them
- **THEN** what they say speaks of the crossing, and of no water one step away nor of a plant ashore

### Requirement: What kills is not said twice in a breath
When a player says that thirst or hunger is killing them, the meter lines' cooldown SHALL start as after any step, and that meter's steps SHALL count as said. What a player says of a wound or of having swum SHALL start it too, since the meter it moves speaks of the same thing. Solo, offline, the same.

#### Scenario: Solo, the health falls with the thirst
- **GIVEN** exactly one player, offline, whose thirst has just reached 0 and who has said so
- **WHEN** 6 s later their health falls below 50
- **THEN** they say nothing yet, and say again that thirst is killing them only when the cooldown has passed

### Requirement: An empty hook in other words
The notice that nothing took the bait SHALL have at least three ways, which take turns by what this player's game has shown. The same with exactly 1 player, offline.

#### Scenario: Solo, three empty waits
- **GIVEN** exactly one player, offline, fishing from the shore
- **WHEN** three waits running bring nothing
- **THEN** the notice row tells it in three ways, and all three say to go again

### Requirement: Whoever was met stays met
Whoever this peer's player has met on an island of the journey SHALL raise no smoke when the guard takes the party back there, and an island whose smoke the player has remarked on, or whose people have called out to them, SHALL NOT be remarked on again in the run. Solo the same.

#### Scenario: Solo, back where the lady lives
- **GIVEN** exactly one player, offline, who has talked to the lady of the cay and is then sent back to it by the guard
- **WHEN** the cay stands again with her out of the view
- **THEN** no smoke points at her and the player does not wonder who is there

### Requirement: A landing line speaks of what was just read
What the player says of the island after its arrival page SHALL take up what that page named and not announce it again (the freighter lies to the east), and an advice in it SHALL be one that a lone player can follow (the bull shark goes for whoever swims alone, and noise scares it off). Solo the same.

#### Scenario: Solo, the river mouth
- **GIVEN** exactly one player, offline, with no companion, who lands on the cay with the river
- **WHEN** they say any of the ways of its line
- **THEN** it says that noise drives the bull shark off, and does not tell them to go in with somebody

### Requirement: Heat at sea under a grey sky
On a crossing under the grey sky of a norte, the heat's first step SHALL be told in words that name no sun overhead (`heat_50_at_sea_nublao`, three of them), as it already is ashore. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, a norte at sea
- **GIVEN** exactly one player, offline, on a raft under a norte's grey sky
- **WHEN** their heat reaches 50
- **THEN** what they say speaks of the cloud, and of no sun that burns

### Requirement: The fire's lesson waits for the guard to go
The lesson that a fire keeps a person company SHALL wait while a soldier is ashore or a boat is in sight, because its fire and its smoke are what the guard comes to. It is said later, once they are gone. The same with exactly 1 player, offline.

#### Scenario: Solo, soldiers in the dark
- **GIVEN** exactly one player, offline, alone at night with a squad ashore and the lesson still to be told
- **WHEN** it would be due
- **THEN** nothing is said of a fire, and it is said once the squad has gone and it is due again

## MODIFIED Requirements

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, or a standard island whose chain or shape has one (the shipwreck reef, the lighthouse, the storm cay, each shape of the reef), this peer's own player SHALL say it once in a bubble only this peer sees (the notice row, when that player cannot speak). Any other island says nothing, and a variant never says the standard's. A joiner hears it on joining. The map page names a variant by its name. Nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Solo lands in the dark
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "La casa del farero, allá pa'l este, 'tá a oscuras... Ahí no queda nadie." once, with the way it lies on that island, and the map page names the island "El faro a oscuras"

#### Scenario: The standard lighthouse says nothing
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said: they say the chain's own once, "Allá pa'l este 'tá la casa del farero, y hay alguien viviendo ahí.", with the way it lies on that island

#### Scenario: Nobody standing to say it
- **GIVEN** a peer whose own player cannot speak (dead, downed or lying at 0 health) when its island turns out to be the dark lighthouse
- **WHEN** the HUD steps
- **THEN** the notice row shows the line and no bubble is drawn

#### Scenario: Solo lands on the shipwreck reef
- **GIVEN** a 1-player run, offline, landing on the standard `wreck_freighter`, with the freighter out of the picture to the east
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "El carguero 'tá pa'l este, trepao en el arrecife. Ahí adentro algo bueno tiene que quedar." once

#### Scenario: Solo lands on two reefs
- **GIVEN** a 1-player run, offline, whose islands 3 and 5 are plain reefs, a horseshoe and a hook
- **WHEN** each has loaded and the HUD steps
- **THEN** the player says each shape's own line once, with the way its empty raft lies, and the map page names them "El arrecife de la herradura" and "El arrecife del anzuelo"

### Requirement: A red rag inland
While the thing somebody left far inland stands with nothing taken from it, out of the view, and this peer's player has not yet been within `seen_tiles` (9) of it with it in view, the player's HUD SHALL show a red rag waving on a pole at the view's edge, where the line from the view's centre to it leaves the band the smoke keeps to, in a small window with an arrow beside it that points the way, as the smoke's. Once an island, `line_delay_s` (9 s) after it stands and never over something the player is saying, the player SHALL say which way it lies from where they are ("Allá pa'l norte hay un trapo rojo en un palo. Alguien dejó algo.", or another of at least five ways, the one they have not said or said longest ago), in a bubble only that peer sees. On the cay where the pole that a bottle's letter tells of stands, they SHALL say that this rag is another one. What hides the smoke inland hides the rag: a screen, fog, a squall, a player at sea, held or taken. It SHALL never cover a HUD window, an arrow or the smoke. Each peer draws its own; nothing is sent and the simulation never changes.

#### Scenario: Solo, on landing
- **GIVEN** one offline player landing on island 3 with the suitcase 50 tiles north
- **WHEN** 9 s pass and they are saying nothing
- **THEN** a red rag waves at the top edge of the view and they say it is to the north

#### Scenario: Solo, seen and left
- **GIVEN** that player
- **WHEN** they walk up to it, take nothing and go back to the raft
- **THEN** the rag does not come back

#### Scenario: Two players
- **GIVEN** a host and a client, both far from it
- **WHEN** the host's player takes something from it
- **THEN** the rag goes on both screens

#### Scenario: Solo, two rags in a run
- **GIVEN** one offline player who said on one island that a red rag flies to the north
- **WHEN** another stands to the north on a later island
- **THEN** they say so in other words, and name the north

#### Scenario: Solo, on the cay of the letter
- **GIVEN** one offline player on the cay where the bottle's letter sends them to a pole with a rag, and a suitcase far inland
- **WHEN** they say where the suitcase's rag flies
- **THEN** they say that it is not the bottle's
