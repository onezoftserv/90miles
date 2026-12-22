## ADDED Requirements

### Requirement: Animals at one size beside a person
Every animal SHALL be drawn at a size that reads true beside a person of 16×28 px: the drawn length in its resting or swimming frame SHALL keep this order, each longer than the one before: rat, hutía, iguana no shorter than the hutía, dog, bull shark longer than the reef shark, tiger longer than the bull shark, sperm whale longest. A picture may be bigger than the creature's cell; the cell in the rules, its reach and its sight SHALL NOT change with the picture. With exactly 1 player, offline, it is the same.

#### Scenario: Three sharks
- **GIVEN** the reef shark, the bull shark and the tiger shark swimming east
- **WHEN** their first swimming frames are measured
- **THEN** the bull shark is longer than the reef shark and the tiger longer than the bull shark, and the reef shark is longer than a person is wide

#### Scenario: A rule is not a picture
- **GIVEN** a solo player beside a creature whose picture grew
- **WHEN** the creature strikes
- **THEN** its reach is the one in its data, unchanged

### Requirement: A body shows through the water
A water creature whose art entry sets `under_water` above 0 SHALL show that much of its body below the water line, with the water's colour laid over it, and above the line as before. On a crossing its picture SHALL be drawn over the sea and under the vessel's deck, so a body that passes under the boards is hidden by them. On an island it is sorted as every other creature. A creature with `under_water` 0, and people, are cut at the line. A creature playing its `hidden` frames shows no more than those frames hold. A solo player and every peer see the same.

#### Scenario: One offline player at the beach
- **GIVEN** one offline player on the sandbar and its reef shark in the shallows
- **WHEN** the shark is drawn
- **THEN** its fin stands above the line and its body shows below it, tinted, and the look keeps the depth of the other creatures

#### Scenario: One offline player on a raft
- **GIVEN** one offline player on a raft crossing with a hammerhead beside it
- **WHEN** the hammerhead is drawn
- **THEN** its picture lies under the deck's depth and over the sea's

#### Scenario: A land animal
- **GIVEN** a rat on the sand
- **WHEN** it is drawn
- **THEN** it has a drop shadow and no water line

### Requirement: Foam keeps no outline
In a creature's sheet, a drop of water or foam of at most 16 pixels that touches nothing else SHALL keep its foam colour, and only the animal SHALL carry the black outline. The art check and the unit test SHALL hold the same rule.

#### Scenario: A leaping needlefish
- **GIVEN** the needlefish's `leap` frames with drops beside the fish
- **WHEN** the sheet is checked
- **THEN** the fish's edge is black, the drops are white or pale blue, and the check passes

## MODIFIED Requirements

### Requirement: The sandbar's creatures
The reef shark SHALL be drawn as a dorsal fin above the surface over its body seen dark through the water below the line, the crossing's passing shark too; the land crab as a side-on crab that scuttles and raises its claws when it steals or pinches; the seagull standing in its nest palm's crown while perched, and flying, with its shadow on the ground below it, while it swoops, flees or returns. The same holds with exactly 1 player.

#### Scenario: A solo player meets all three
- **GIVEN** a solo sandbar run with a swimmer near the shark, a crab at night and a gull by day
- **WHEN** the shark circles, the crab pinches and the gull swoops
- **THEN** the shark shows its fin above the water and its body as a dark shape under it, the crab raises its claws, and the gull flies with its shadow below it on the ground

#### Scenario: A perched gull sits in the crown
- **GIVEN** a host and a client, a gull perched on its nest palm
- **WHEN** both draw it
- **THEN** on both peers it stands on the crown's nest point, drawn over the crown, with no shadow of its own on the sand

#### Scenario: The crossing's shark
- **GIVEN** a solo raft crossing whose shark pass comes
- **WHEN** the shark passes beside the raft
- **THEN** it is drawn as its fin over the crossing sea, playing the same animation on the host and on any client

### Requirement: The fin stays off the deck
While a crossing shark is warned beside a vessel, circles it, strikes it or leaves, every pixel its frames draw above the water line SHALL lie outside each intact deck's and board's rect and inside the crossing's sea. The body under the line is drawn under the deck, so the boards hide what passes below them. Art never moves the shark: it is drawn at its synced position, bobbing at most 1 px in place, so the shoo point stays on the fin. A solo crossing looks the same.

#### Scenario: A solo raft crossing's shark pass
- **GIVEN** a 1-player raft crossing, offline, whose shark pass names the east side
- **WHEN** the fin is drawn on every frame from its warning to its retreat
- **THEN** the box of its frame's drawn pixels above the line, at its drawn position, never overlaps the deck's rect and stays inside the sea's rect

#### Scenario: A solo board crossing's shark pass
- **GIVEN** a 1-player board crossing, offline, whose shark pass comes
- **WHEN** the fin is drawn from its warning to its retreat
- **THEN** its drawn box above the line never overlaps any intact board's rect

### Requirement: The shark reads from every side
The reef shark SHALL be drawn as a fin over a tapered body with a tail that sweeps, with the water line marked by the fin's base and by foam broken into dashes that drift along it, never a solid bar, and SHALL have facing variants of its patrol, circle and move animations: side frames, and heading up and down. No frame's drawn pixels reach more than 16 px from its centre on either side, and the fin keeps its contrast on shallows and deep water. A solo player sees the same shark.

#### Scenario: A solo player sees a shark head north
- **GIVEN** a sandbar built for one offline player, its reef shark patrolling and heading mostly north
- **WHEN** it is drawn
- **THEN** it plays `patrol_up`, the fin edge-on, and when it turns east it plays `patrol_side` unmirrored

#### Scenario: No solid foam bar
- **GIVEN** a shark drawn at its water line
- **WHEN** the foam on the line is read
- **THEN** no dash is longer than 6 px, with a gap between two dashes

### Requirement: The iguana drawn side-on
The iguana SHALL be drawn from its own side-on sheet of 36×20 frames in the master palette with the black creature outline: `idle` (two frames, the head bobbing), `move` (two), `bask` (flat on its belly, eyes shut), `bay` (head up, jaws open, the dewlap out) and `cower` (pressed flat, eyes open). The frames face right and are mirrored while its synced facing points left, so every peer sees which side its tail is on. Its windup is drawn as every creature's tell. The raw iguana has a hand-drawn icon that meets the item icon rules (parts at least 3 px thick, a black edge ring). A solo player sees the same.

#### Scenario: Which way it looks
- **GIVEN** a client drawing an iguana that rests facing left, then basks at noon, then is cornered
- **WHEN** it draws each
- **THEN** it plays `idle` mirrored, then `bask` mirrored, then `bay` facing the player it bites

### Requirement: The feral dog drawn side-on
The feral dog SHALL be drawn from its own side-on sheet of 36×26 frames in the master palette with the black creature outline: a lean dog with a dark brindle coat and eyeshine, its shoulder at a person's hip, as `idle`, `move` (a trot of 4 frames), `growl`, `set` (crouched to spring), `den` (lying, head up), `feast` (head down, eating), `calm` (lying, head on its paws) and `cowed` (low, tail tucked). FEAST, CALM and COWED play their own frames. Frames are mirrored while its synced facing points left. A solo player sees the same.

#### Scenario: A night on a client
- **GIVEN** a client drawing a feral dog that lies at its den, growls at a player, then by night crouches and darts at them, then eats a fish
- **WHEN** it draws each
- **THEN** it plays `den`, then `growl` facing the player, then `set` with the creature tell, then `move`, then `feast`, each mirrored when the dog faces left

### Requirement: Every creature is drawn from frames
Every shipped creature that is not a weather or crossing boss proxy, a patrol boat or a shore soldier SHALL be drawn from its own sprite frames by its look, with an art entry of its own: the hutía, the stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas included. A creature whose file has only a `drawn_shape` is still drawn from that shape by the mood until it has frames. Water creatures are drawn at the water line with no shadow, what is under it cut off or seen through the water as their art entry says; land creatures stand on a drop shadow. The same holds with exactly 1 player, offline.

#### Scenario: A solo player on a beach with the hutía, the dogs and the colony
- **GIVEN** a single offline player and a hutía, a stray dog, a gull colony and a tied dog on a beach
- **WHEN** they are drawn
- **THEN** each plays `idle` from its own frames and the mood draws no shape for any of them

#### Scenario: The water creatures' states
- **GIVEN** a moray and a man o' war in the shallows
- **WHEN** the moray hides, rises and sinks, and the man o' war rests after a sting
- **THEN** they play `hidden`, `rise`, `sink` and `rest`, at the water line, with no shadow

#### Scenario: A creature with only a shape
- **GIVEN** a creature file with a `drawn_shape` and no frames
- **WHEN** it is drawn
- **THEN** its look shows nothing and the mood draws its shape
