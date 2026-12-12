## MODIFIED Requirements

### Requirement: Water structures
A rain catcher SHALL yield rain cups while it rains (squall): 1 rain cup into the catcher for every 30 s of continuous rain while it holds fewer than 3, held there until a player takes it; rain that stops restarts the count toward the next cup and keeps the cups already in it, so a whole squall (120 s) leaves 3 in an untouched catcher. This changes `docs/ITEMS.md` and `docs/GAME_DESIGN.md` ("once per squall"). A solar still (`destilador`, "The solar still") SHALL yield 1 still cup for every 150 s of sun while the sun is up (dawn, day or dusk), holding at most 2, which changes the "1 per 12 in-game hours" of `docs/ITEMS.md`. Rain is the weather named by the recipe's `produce_on_weather_id` (`squall`), read from the climate the sky writes. One offline player builds, fills and empties both alone.

#### Scenario: A rain cup fills during a squall
- GIVEN a built rain catcher and a solo player
- WHEN a squall has been falling on it for 30 s
- THEN the catcher holds 1 rain cup and the player can take it

#### Scenario: A whole squall fills three
- **GIVEN** an empty rain catcher that nobody touches, solo and offline
- **WHEN** a squall falls on it for 120 s
- **THEN** it holds 1 cup at 30 s, 2 at 60 s and 3 at 90 s, and still 3 at 120 s

#### Scenario: Taking cups makes room
- **GIVEN** a rain catcher holding 3 cups during a squall
- **WHEN** a solo player takes them and the rain goes on for 30 s more
- **THEN** the catcher holds 1 cup

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3). With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With a plastic jug in hand at an empty pot on a lit fire the pot SHALL offer to distil ("Distilling seawater"); with any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

#### Scenario: Solo cooks on a reef
- **GIVEN** one offline player on a generated reef with no workbench, standing at a fogatica they lit, carrying the pot, 1 raw crab, 1 raw fish and 1 salt
- **WHEN** they press with the pot in hand, then with the crab, the fish and the salt in hand, and then hold interact 4 s with nothing in hand
- **THEN** nothing is cooked at 3.5 s; at 4 s they carry 2 sancocho salao, the crab, the fish and the salt are gone, and the pot still stands on the fire

#### Scenario: A tool in hand leaves the fire alone
- **GIVEN** a pot with 2 fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing and the fire's put-out prompt answers

#### Scenario: A fogatica dies under the pot
- **GIVEN** a pot with 1 fish and 1 salt in it on a fogatica
- **WHEN** the fogatica goes out
- **THEN** the pot, the fish and the salt lie on the ground where it stood

## ADDED Requirements

### Requirement: The solar still
The solar still (`destilador.tres`) SHALL be a ground recipe: 1 plastic jug and 1 nailon, 3 s, offered while either is in hand, on the packed kit's ground (beach, dune, rock, scrub or shingle), with no bench. It counts sun only while the sun is up (the dawn, day and dusk phases), with no rain falling and on a cell with no shade; night, rain and shade pause it and keep what it counted. A press takes the cups that fit. Its cups SHALL reach every client.

#### Scenario: Solo sets up a still on a reef and drinks from it
- **GIVEN** one offline player on a reef with no workbench, carrying a plastic jug in hand and a nailon, at the start of the day phase
- **WHEN** they hold interact 3 s on open beach and 150 s of clear day pass
- **THEN** a still stands on their cell, the jug and the nailon are gone, it holds 1 still cup, and a press puts the cup in their bag

#### Scenario: Night, rain and shade do not distil
- **GIVEN** a still that has counted 100 s of sun
- **WHEN** 300 s of night pass, then 120 s of squall in the day phase
- **THEN** it holds no cup, and 50 s of clear day after that give it 1

#### Scenario: Two at most
- **GIVEN** a still nobody empties
- **WHEN** 600 s of clear day pass
- **THEN** it holds 2 still cups

#### Scenario: A still in the shade
- **GIVEN** a still standing on a shaded cell (a reef's cave)
- **WHEN** 300 s of clear day pass
- **THEN** it holds no cup

### Requirement: Taking the still down
A still that holds no cup SHALL be taken down by the rule of "Taking a structure down" in 2 s, giving back the plastic jug and not the nailon, which tears. A still holding water gives the water first. One offline player takes it down alone.

#### Scenario: Solo takes an empty still down
- **GIVEN** one offline player beside an empty still
- **WHEN** they hold interact for 2 s
- **THEN** the still is gone and they carry 1 plastic jug and no nailon

### Requirement: Distilling seawater
At a pot that stands empty on a lit fire (a ground fire, a bench fire or the raft's tin stove), a player with a plastic jug in hand SHALL distil by holding interact for the pot table's 10 s, while the fire has more than the table's 60 s of burning left (the pot's `hot`, which the host sets and every client sees). When the hold completes the host takes 60 s off the fire's burning and gives the player 1 still cup (it lies by the fire when it does not fit); the jug stays in hand. With 60 s or less of burning left, or with anything in the pot, the jug offers nothing there, and a hold the host finds cooled spends nothing. A client never distils. One offline player does it alone.

#### Scenario: Solo distils two cups from a fogatica
- **GIVEN** one offline player on a reef at a fogatica they just lit (150 s), with the pot standing empty on it and a plastic jug in hand
- **WHEN** they hold interact 10 s, and then 10 s again
- **THEN** there is no cup at 9.5 s; they carry 2 still cups, the jug is still in hand, and the fire has 10 s of burning left

#### Scenario: A fire too low does not distil
- **GIVEN** a pot standing empty on a fire with 50 s of burning left and a player with a plastic jug in hand and a driftwood
- **WHEN** they look at the fire
- **THEN** the pot offers nothing; after they feed the fire a driftwood it offers to distil

#### Scenario: A full pot does not distil
- **GIVEN** a pot with 1 fish in it on a lit fire and a player with a plastic jug in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing
