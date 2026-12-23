## MODIFIED Requirements

### Requirement: The family's boat's crossing
Once the hurricane has passed, the tied family's boat SHALL carry everyone within 6 tiles of it to the next island: a boat of 160 integrity, 60 to 75 s at sea before the ramp's scaling, with threats, sharks and squall damage at half and nobody thrown off. Rosita's husband takes it back home, so it is not beached on the next island, and it brings the party's finished raft in tow ("A boat tows the raft"); a party with none finds the parts of a raft left by others on the final bar, as any party that lands with no raft does. While the hurricane is warned or blowing its launch is refused as every route's is, and its prompt says why. With exactly 1 player, offline, the lone player rides it alone.

#### Scenario: Solo leaves on the family's boat
- **GIVEN** a 1-player run, offline, on the storm key with the boat tied, the hurricane passed, no raft built and the next island the final bar
- **WHEN** the player starts the boat's route beside it
- **THEN** they cross on a boat of integrity 160 and land on the final bar, where no raft of theirs is beached and the raft site holds the leftover parts

#### Scenario: The boat waits out the storm
- **GIVEN** exactly one offline player beside the tied boat while the hurricane is warned
- **WHEN** they start its route
- **THEN** it is refused with the rough-sea line, the prompt shows that line, and nothing is spent

### Requirement: Steal the guard's dinghy
Route `chalupa` SHALL be the patrol squad's own dinghy, offered only by the patrol dinghy's set piece (island-generation "The patrol dinghy"): the host grants it mid-stay as a route granted by anything but an NPC's favour (escape-routes "A route granted by an effect"), already found and carried by nobody by name, its carrier on the free shore water cell nearest the dinghy's landing cell. Its carrier SHALL draw nothing of its own: the squad's beached dinghy is its look. It SHALL be usable only while no shore soldier stands within 4 tiles (data, `RouteData.guard_radius_tiles`) of its carrier; every peer reads that from the soldiers' synced places, so a soldier coming back stops a hold under way, as the captive's "Soltar" handle is stopped, and the host refuses a start request for it while one stands by. When the squad heads back, rows out or is gone with its boat before anyone took it, the host SHALL take the carrier away on every peer (`RouteData.carrier_leaves`: its going is the host's and reaches every peer and every joiner, as a tended carrier's does).

A player within reach holds 1 s, *Robar la chalupa de la guardia*, and the host starts it as any route: no requirement, not seen at launch (the boat is watching its squad), FIXED capacity 4 within 5 tiles of the carrier. It is a rowed boat of integrity 120, 75 to 90 s, sharks ×0.75, nobody thrown off, itself not beached on arrival: a finished raft comes in tow ("A boat tows the raft"), one only begun stays on the island. Starting it SHALL set the run flag `set_piece:patrol_dinghy:robada` and give the player who stole it the patrol's logbook page (`bitacora_guardia`) when it fits their bag, nothing otherwise. A rider who was a captive (sitting in the dinghy or led within reach of it) and stands SHALL be freed as the dinghy leaves; a captive who is down is no rider and stays with the guard. The carrier is gone on every peer once its riders leave, and the boat it belonged to is left without it (guardacostas-stealth "A boat whose dinghy was stolen"). Solo: the one offline player steals it and rows away alone.

#### Scenario: Solo, the theft
- **GIVEN** one offline player beside the offered dinghy, no soldier within 4 tiles, an unfinished raft on the island and room in their bag
- **WHEN** they hold 1 s on it
- **THEN** they leave the island in the dinghy with no boat seeing the launch, the flag `set_piece:patrol_dinghy:robada` is set, the logbook page is in their bag, and the unfinished raft stays behind

#### Scenario: A soldier beside it
- **GIVEN** the offered dinghy and a soldier walking back to within 3 tiles of it while a player holds on it
- **WHEN** the soldier comes within 4 tiles
- **THEN** the hold stops, the dinghy cannot be used, and it can be again once every soldier is more than 4 tiles off

#### Scenario: Four aboard
- **GIVEN** four players within 5 tiles of the carrier
- **WHEN** one of them steals it
- **THEN** all four leave, and no companion who takes a seat fits (Yunior, who takes none, still does)

#### Scenario: A full bag
- **GIVEN** a player whose bag has no room for the page
- **WHEN** they steal the dinghy
- **THEN** they leave in it and get no page

#### Scenario: A teammate in the dinghy
- **GIVEN** a host's player captured and sitting in the beached dinghy, and a client's player who steals it
- **WHEN** the dinghy leaves
- **THEN** both are riders and the host's player is no longer a captive

#### Scenario: Its look
- **GIVEN** the offered dinghy
- **WHEN** it is drawn on any peer
- **THEN** its carrier shows no picture of its own, and the squad's beached dinghy is drawn on its landing cell
