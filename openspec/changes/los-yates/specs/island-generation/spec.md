# Spec Delta

## ADDED Requirements

### Requirement: The yacht flat's painter
The painter of layout rule `YACHT_FLAT` SHALL paint the reef painter's ground and then lay one flat of shallows off the island's long north or south coast: the water within 18 columns and 14 rows of the flat's middle and 13 cells of the land (one less a column past the eleventh), at least 4 cells from the grid's edge, the middle lying 8 cells from the land and at least 28 columns from the middle of the lee beach. Only deep water becomes shallows: the land, its count and every distance to water are the reef painter's. It SHALL mark six berths on the flat, within 14 columns and 10 rows of its middle so that all lie off one coast, each 6 to 10 cells from the land, the first at 6, and at least 6 tiles from every other, and an attempt with no such coast or no room for six paints nothing and fails. A POI whose placement is `BERTH` stands on one of the berths the painter marked, and nowhere else. The party's size changes nothing.

#### Scenario: Only the sea changes
- **GIVEN** the same dice handed to the reef painter and to the yacht flat's painter
- **WHEN** both paint
- **THEN** every cell that differs was deep water and is shallows, the land counts are equal, and six berths lie in the shallows six or more tiles apart

#### Scenario: No room
- **GIVEN** a chain whose island is too short for a flat 28 columns from its beach
- **WHEN** the painter runs
- **THEN** it paints nothing and gives one reason

### Requirement: The yacht graveyard
The shipwreck reef SHALL list the variant `yates` (weight 0.5 against the freighter's 1.0), named "El cementerio de yates", painted with the yacht flat. It places the six yachts on the berths, the flotsam line, the palms and Ramón's son's raft, and no freighter: no hull, galley, ship rats or nailed plates. It offers the chain's routes, its wreck row with a hint of its own, and the board at weight 0.5, whose starter, the yacht club's shed (`caseta_club`: a workbench under a 3×3 roof with a tarp, a hardwood and 2 rope, and no board), stands only when the board is offered. Run seed 0 gives the freighter, whose text and hash are what they were. Exactly 1 player can build a raft from what lies ashore, with no dive.

#### Scenario: A solo graveyard
- **GIVEN** island 5 of a 1-player run with the yachts drawn, for each of twenty run seeds
- **WHEN** it is generated
- **THEN** no island is the fallback, each holds six yachts in the shallows 6 to 10 tiles from the land and more than 14 from the landing, the blue raft, and at least 6 driftwood, 2 inner tubes and 3 rope ashore

#### Scenario: The board
- **GIVEN** a yacht graveyard that offers the board
- **WHEN** its pick-ups ashore are read
- **THEN** the club's shed stands with its tarp, hardwood and rope, and no surfboard lies ashore

### Requirement: The six yachts
Each yacht SHALL be a standing POI that is a vault under water, holding: *Miss Hialeah* a surfboard; *Dulce Vida* 3 cans of food, a sugar and 2 beers; *Segunda Hipoteca* 8 nails, 2 resin and pliers; *Viento Prestao* a tarp, 2 rope and 2 cloth; *Pulmón Libre* fins and a wetsuit scrap; *Cero Impuestos* binoculars, 2 flares and a bottle of rum. Its goods are seen from outside: a player who comes within 9 tiles of a shut yacht reads what it holds, once a stay each, nearest first and one note at a time, after one note that says how a yacht is opened and that the bank takes three. Nothing is read once no more may be opened.

#### Scenario: Read from the shore
- **GIVEN** one offline player standing on the dry ground nearest a yacht 6 tiles out
- **WHEN** they stay there
- **THEN** they read how a yacht is opened, and then what that yacht holds, without swimming

### Requirement: Three yachts of six
A dive that spends 3 s within 1.5 tiles of a shut yacht SHALL open it: its goods go into the diver's bag and what does not fit floats up where they dive, on the host. A dive opens one yacht at most; coming up first, or swimming off to another, starts from nothing; swimming on top does nothing. The party's dives add up, and with the third yacht open the sand buries the rest for the stay. Exactly 1 player makes all three dives.

#### Scenario: Three dives alone
- **GIVEN** one offline player with 30 energy or more
- **WHEN** they dive 3.5 s at three yachts in turn
- **THEN** the three are open, their goods are the player's or afloat beside them, the other three are buried, and a fourth dive opens nothing

#### Scenario: Four divers at once
- **GIVEN** four players diving at four yachts in the same three seconds
- **WHEN** the time is up
- **THEN** three yachts are open and three are buried
