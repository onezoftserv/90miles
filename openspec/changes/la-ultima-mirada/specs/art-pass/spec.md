## MODIFIED Requirements

### Requirement: What comes over the sea comes from outside the picture
On a crossing whatever comes over the sea or goes away over it, a swell, a cutter, a boat, a rock, driftwood, a mat, a waterspout, flotsam, a thing that floats by, a bird that flies off, SHALL enter over the edge of the picture and leave over it, and SHALL NOT appear or vanish inside it. The edge is the picture's own, for any window, zoom or phone, and not the sea's the rules count by; a kick of the camera does not move it. A fish that leaves the hull (the remora shooed off, the needlefish at daybreak) goes down into the sea as it swims off: in 6 steps, 2 px lower and fainter at each, until nothing of it is seen, before it is gone. The sperm whale, once its flukes stand out of the water, goes under in 6 steps too, 3 px at each. When it reaches the vessel, and what can be met, grabbed or touched, do not change. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, a wider window
- **GIVEN** one offline player on a crossing whose picture is wider than another's
- **WHEN** a swell is called on both
- **THEN** each crest starts beyond its own picture, and both land on the same second

#### Scenario: Solo, a waterspout goes by
- **GIVEN** one offline player and a waterspout that has passed the raft
- **WHEN** its foot has left the picture
- **THEN** what is left of it over the edge is still drawn, until nothing is

#### Scenario: Solo, the booby leaves
- **GIVEN** one offline player with a booby on the raft
- **WHEN** a squall sends it off
- **THEN** it flies until it is out of the picture, and is not gone over open water

#### Scenario: Solo, the remora is shooed off
- **GIVEN** one offline player who shoos the remora off the hull
- **WHEN** it swims away
- **THEN** it sinks and pales a step at a time, and nothing of it shows in the frame in which it is gone

#### Scenario: Solo, the whale dives
- **GIVEN** one offline player on a far crossing beside a sperm whale that has breathed
- **WHEN** it goes down
- **THEN** its back goes, its flukes stand up, and they are under before it is gone

### Requirement: The vessel rides the sea
On a crossing every hull, the shared deck or each rider's board, SHALL be drawn riding the sea: it rises and sinks and rolls in whole pixels, in steps read from the crossing's clock and plan. It is a slow wave on an easy sea, a harder one while the weather has the sea up and in the 12 s before a squall's blow, and a faster and harder one in the blow; the count of waves SHALL never jump from one to the next. The big swell SHALL lift and roll it as it goes under, a row of boards one after another: the first as the swell lands, each of the others as the crest gets to it, and whoever swims beside one with it. A roll moves each column of the hull's picture by whole pixels round its middle while the water line stays where the sea is; the picture is never turned, scaled or repainted. How far each vessel moves is data: a car less than a raft, and a board does not roll.
One answer, `CrossingRide.at(crossing, point)`, SHALL say how far a thing on the planks at a point is drawn from its place, and the deck, the boards, the mast and its sail, the stove, the fittings, the leaks, the fisherman, the companions, a creature on a rider's head and the riders aboard all take it. It works for any picture of any vessel. No body, node, rect or point of the crossing moves, nothing is sent, and a late joiner's hull is on the same step for the same clock. The ride is motion, not a flash: it stays with "Reducir destellos" on. A solo crossing rides the same.

#### Scenario: A lone rider on an easy sea
- **GIVEN** one offline player on a raft with a mast, a stove and a leak
- **WHEN** 7 s of an easy sea go by
- **THEN** the deck, the mast, the stove, the leak and the player are drawn moved by the same whole pixels at every step, one pixel up or down and one of roll at most, and the player's body, the mast's point and the deck's rect have not moved

#### Scenario: The sea gets up
- **GIVEN** one offline player on a raft with a squall 20 s ahead
- **WHEN** it is 12 s away, and then blows
- **THEN** the raft rides harder, and then harder and faster, and no step is more than two pixels from the one before it but for the blow itself

#### Scenario: Any vessel
- **GIVEN** crossings by raft, by boat, by car, on the turtle and on boards, each with one offline player
- **WHEN** each is drawn through a whole cycle
- **THEN** each rides within what the tuning gives its vessel, the boards ride out of step with one another and none of them rolls

#### Scenario: The same step on both screens
- **GIVEN** a host and a client in a raft crossing
- **WHEN** both draw it at the same plan time
- **THEN** both show the deck on the same step and the same roll

#### Scenario: Four boards and a swell
- **GIVEN** four riders on a row of boards and a swell called from the west
- **WHEN** it lands and runs on
- **THEN** the westernmost board rises as it lands, alone as with one offline player, and each of the others with the crest under it, none before

## ADDED Requirements

### Requirement: What is over a figure goes where the figure is
What is written or marked over a player (the name tag, a speech bubble and its tail, the change floats, the marks over the head, the dots of one who sees what is not there, the chevron over one who is down, a prompt over them) SHALL stand over the figure as it is drawn, not over its place in the rules, wherever the two part: dragged, on the way over the side and back, held on to a hull, or swimming beside a hull whose picture is wider than its deck. The rock of the sea is left out, so no words go up and down with it. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, beside the raft
- **GIVEN** one offline player in the water against the raft's side, drawn 12 px or more off their place
- **WHEN** they say something
- **THEN** the bubble's tail points at their head and not at the planks

### Requirement: A light on the sea goes with what it is on
By night the pool of clear water round a rock, a piece of driftwood or flotsam SHALL be where that thing is drawn: one that has struck a hull and is pushed aside takes its pool along, driftwood that came apart has none once its halves are under, and a shove of the sea slides the pools with all the rest. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, a rock at night
- **GIVEN** one offline player on a night crossing whose raft a rock strikes
- **WHEN** it is thrown aside and goes on astern
- **THEN** the pool of clear water is round it all the way, and none runs beside it over empty water

#### Scenario: Solo, driftwood at night
- **GIVEN** one offline player on a night crossing whose raft a piece of driftwood strikes
- **WHEN** its halves have gone under
- **THEN** no pool of clear water is left over the empty sea
