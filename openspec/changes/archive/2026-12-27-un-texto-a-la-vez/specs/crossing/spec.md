## MODIFIED Requirements

### Requirement: Overshoot warning line
While the vessel is still pushed and has drifted at least the warn share, the crossing HUD's line SHALL say "¡Nos vamos pa'l este!". When a navigator aboard starts holding the course it SHALL say "¡Rumbo aguantao, asere!" for the usual line time (one of several ways). When the course is lost because that navigator went overboard, and they hold it again once back aboard, it SHALL say so in other words («De vuelta arriba, y la corriente haciéndose la boba.», several ways): nobody is cheered for the steering who just fell in. No warning SHALL show while the course is held. The drift line SHALL come after every other line, the warning and the first way of holding the course SHALL fit one row (at most 29 characters), and every other way two. The same holds with exactly 1 player.

#### Scenario: A lone rider is warned and a navigator cancels it
- **GIVEN** exactly one player, offline, steering a tarp-sail raft just short of the warn share
- **WHEN** the raft drifts past it, and then the rider takes the compass and the charts
- **THEN** the line says "¡Nos vamos pa'l este!" and the gauge is alert red, then "¡Rumbo aguantao, asere!", then nothing once the tell's time is up, and the raft drifts no more

#### Scenario: Solo, back aboard
- **GIVEN** one offline navigator holding the course on a raft in the Gulf Stream
- **WHEN** they fall in and climb back aboard
- **THEN** the line says they are back aboard and that the current gained nothing by it, and not "¡Rumbo aguantao, asere!"

### Requirement: Encounters at sea
On a raft crossing left from the coast cay (the journey's island 2) or later, each encounter in the crossing tuning (a castaway on a wrecked raft, a turtle tangled in a net, a dolphin pod, another raft) SHALL rarely drift down a lane by its own chance. Each SHALL name in its data the first island of the journey it may be met leaving; the ramp's stage, which is 0 on both opening islands, SHALL only add to its chance. A rider who takes it SHALL help it: every rider's Ánimo SHALL rise and that rider SHALL receive its gift (a thing from the castaway's wreck, the turtle's tangled net), which floats beside the deck when it does not fit in the bag ("What the sea takes"). An encounter that drifts past the vessel untaken SHALL lower every rider's Ánimo. The crossing SHALL show a line as each comes into sight, which says what it is and what can be done for it from the deck, and a line for either outcome, and clients SHALL mirror the host's outcome.

#### Scenario: A lone rider pulls the castaway aboard
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway
- **WHEN** they take the castaway from the deck
- **THEN** their Ánimo rises, they carry one more item, and the line says the castaway is aboard

#### Scenario: A lone rider leaves the castaway behind
- **GIVEN** the same crossing
- **WHEN** the castaway drifts past the vessel untaken
- **THEN** the rider's Ánimo falls and the line says the castaway fell behind

#### Scenario: A lone rider frees a tangled turtle
- **GIVEN** one offline player on a raft crossing whose plan holds a turtle in a net
- **WHEN** they take her from the deck
- **THEN** their Ánimo rises and they carry the tangled net

#### Scenario: A lone rider reaches out to a passing pod
- **GIVEN** one offline player on a raft crossing whose plan holds a dolphin pod
- **WHEN** they take it from the deck
- **THEN** their Ánimo rises and they carry nothing more

#### Scenario: Never off the sandbar
- **GIVEN** a crossing left from the sandbar
- **WHEN** its plan is rolled
- **THEN** it holds no castaway

#### Scenario: Solo, the second crossing can meet somebody
- **GIVEN** one offline player leaving the coast cay by raft, in a run whose seed deals that crossing a castaway
- **WHEN** they launch
- **THEN** the castaway drifts by, as on any later crossing, and nobody drifted by on the crossing before it

#### Scenario: Solo, somebody in the water
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway, a turtle in a net or a dolphin pod
- **WHEN** it comes into sight
- **THEN** the line names it and says to get close to it, before it can be lost

### Requirement: The Gulf Stream on mid and far crossings
On a crossing that leaves an island of the mid or far distance band (its chain's band, data: on the shipped journey islands 3 and 4 are mid and island 5 mid or far; a drawn island is the coast), every peer SHALL give a vessel with less current of its own the Gulf Stream's current (data, 1 tile/s), from what it already knows (the session's island keeper), once the crossing's plan is known, with nothing more sent. The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, the vessel's own drift factor scales it, and the overshoot costs energy on landing and the vessel. Swimmers' routes and routes with as much current of their own or more SHALL keep their own. The final crossing keeps the Strait's current ("The Gulf Stream on the final crossing"). A crossing given the Stream SHALL open with a line naming it, for a time of its own (data): one of its ways while the course has nobody to hold it; with the course held from the start (a navigator aboard, or the party's position known), one of others, which tell the navigator that with them aboard it can go by itself, and anybody else that the course is set. Where that crossing opens with the cutter's warning too, the warning SHALL come after the Stream's line, whole. No opening line SHALL show before a peer knows which sea the crossing rides. Solo: the same with one rider, who steers it alone; with nobody aboard there is nobody to cut it.

#### Scenario: Solo, a raft in the Stream
- **GIVEN** one offline player aboard a raft leaving island 3
- **WHEN** 10 s pass
- **THEN** the raft has drifted 2.5 tiles east, the HUD opens with the Stream's line and shows the drift gauge

#### Scenario: Nobody aboard
- **GIVEN** a raft leaving island 5 whose only rider is in the water
- **WHEN** 10 s pass
- **THEN** the raft has drifted 10 tiles east

#### Scenario: Solo, carried past the island
- **GIVEN** one offline player at energy 100 aboard a raft leaving island 3, who swims beside it for the first 40 s and then climbs back aboard
- **WHEN** the crossing ends and the party lands
- **THEN** the offset reached 40 tiles, the player lands on the island they chose with 30 less energy, and no raft is beached there

#### Scenario: The coast and the cay off the journey
- **GIVEN** a raft leaving island 2, and another leaving the secret cay found from island 4
- **WHEN** either crossing ends
- **THEN** each records a drift offset of 0 tiles and neither opens with the Stream's line

#### Scenario: A route with its own current
- **GIVEN** the Gulf Stream route (2 tiles/s of its own) leaving island 4
- **WHEN** the crossing begins
- **THEN** it keeps its own current and the HUD does not open with the Stream's line

#### Scenario: Both peers drift alike
- **GIVEN** a host and a client aboard a raft leaving island 3
- **WHEN** the crossing runs
- **THEN** both peers' vessels ride the Stream, the client's offset follows the host's, and both open with the Stream's line

#### Scenario: Solo, a navigator from the start
- **GIVEN** one offline player with Navegación 2 aboard a raft leaving island 3
- **WHEN** the crossing opens
- **THEN** the line says «La corriente del Golfo va pa'l este. Contigo arriba, que vaya sola.» or another way of it, and none asks for a compass

#### Scenario: Solo, the Stream and the cutter
- **GIVEN** one offline player leaving island 3 on a crossing whose plan holds the cutter's early warning
- **WHEN** it opens
- **THEN** the Stream's line has its whole time, and the cutter's warning shows after it for its own
