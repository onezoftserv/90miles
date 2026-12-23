## MODIFIED Requirements

### Requirement: Shooing the shark
A shark pass's fin SHALL circle 1 tile off the side its pass names for the 5 s before the strike: beside the shared vessel's edge, beside the board next in turn, or beside the swimmers with no vessel. A rider aboard within 1 tile of the fin who holds interact on it for 1 s before the strike shoos it: it leaves and bites and hits nothing. On a route whose riders each ride a board, the rider of the board it circles SHALL reach it from anywhere on that board, on either side and wherever the board stands in the row, and nobody SHALL reach it from another board. A hold still running at the strike shoos nothing. A solo rider shoos alone, or a lone swimmer climbs aboard before the strike.

#### Scenario: Solo shoos the shark
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 30 s on the west side
- **WHEN** the player stands at the west edge and holds interact on the fin from 27 s to 28 s
- **THEN** the shark leaves and the raft is at 100 at 30 s

#### Scenario: Too late to shoo
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 30 s on the west side
- **WHEN** the player starts holding interact on the fin at 29.5 s
- **THEN** the shark strikes at 30 s and the raft is at 80

#### Scenario: A tired solo swimmer climbs out in time
- **GIVEN** a 1-player raft crossing whose player swims at energy 15 within 1 tile of the raft at 100, and whose shark pass strikes at 30 s
- **WHEN** the player holds interact on the raft's edge from 25 s to 28 s
- **THEN** the player is aboard at 28 s, nobody is bitten, and the raft is at 80 after the strike

#### Scenario: A teammate saves a tired swimmer
- **GIVEN** a 2-player raft crossing whose client swims at energy 15 and whose shark pass strikes at 30 s on the east side
- **WHEN** the host stands at the east edge and holds interact on the fin from 26 s to 27 s
- **THEN** the shark leaves, the client's health is unchanged and the raft is at 100

#### Scenario: Three boards, the inner side of the last one
- **GIVEN** three riders on a board each, and a fin that circles the first one's board on the side of the other two
- **WHEN** its rider holds interact from anywhere on the board
- **THEN** the shark leaves, and neither of the others could have reached it

### Requirement: Board hits
A shark pass on a board crossing SHALL first take a swimmer who meets its strike conditions, as on any crossing; otherwise it hits one intact board. A rock or debris SHALL hit one intact board when its lane overlaps the row of boards (crossing "Scrolling hazards"), and none when it misses the row. The first such board hit takes the first rider's board, and each later one takes the next intact board in rider order, wrapping round. A shark pass takes its turn as its fin comes, shooed or not, and strikes the board it circles; when that one broke meanwhile it strikes none. With exactly 1 player, the lone board takes every hit.

#### Scenario: Hits go round the boards
- **GIVEN** 3 riders aboard their boards at 60, nobody in the water
- **WHEN** a rock comes, and then the fin of a shark pass and its strike
- **THEN** the first rider's board is at 20, the second rider's at 40, and the third rider's at 60

#### Scenario: A broken board is skipped
- **GIVEN** 2 riders whose first board broke and whose second board is at 60, with the first rider swimming at energy 50 and not bleeding
- **WHEN** a rock comes
- **THEN** the second board is at 20 and the swimmer is untouched

#### Scenario: A rock beside the row misses every board
- **GIVEN** 3 riders aboard their boards at 60, the row on the line
- **WHEN** a rock passes in lane 6
- **THEN** every board is still at 60

#### Scenario: A rock between the fin and the strike
- **GIVEN** 2 riders aboard their boards at 60 and a fin that circles the first one's
- **WHEN** a rock hits before the shark strikes
- **THEN** the rock takes the second board, and the shark the first

### Requirement: The squall's blow in the plan
A squall's blow (the 15 s after its hit) SHALL hold no rolled beat, and it overrides Crossing pacing's calm start, first-beat window and spacing, but it never moves the reef line. A rock or debris falls in the 10 s before a squall hit at 16 s or later. A squall that hits behind the reef line SHALL move no beat and add none: the reef's own rocks are the hazard before it, and no beat comes less than the pacing's minimum gap before them. The same holds with exactly 1 player.

#### Scenario: The squall's blow is left clear
- **GIVEN** a rolled plan whose squall hits at 50 s
- **WHEN** its beats are read
- **THEN** no rolled beat falls after 50 s and before 65 s, and a rock or debris falls between 40 and 50 s

#### Scenario: A squall carried from the island hits early
- **GIVEN** a 1-player raft crossing launched with a squall warned on the island to hit 4 s in
- **WHEN** its plan is rolled
- **THEN** the squall hits at 4 s, no rolled beat falls before 19 s, and the first rolled beat falls between 19 and 28 s

#### Scenario: Solo meets the reef line in the blow
- **GIVEN** a 1-player 75 s raft crossing whose squall hits at 62 s, the player tied down, and whose reef line has its gap at lane 3 at 71 s
- **WHEN** the player unties at once after the hit and holds the east paddle from 66 s to 70 s
- **THEN** the raft is 3 tiles east of the line at 70 s, both reef rocks pass it at 71 s, and the raft is at 70

#### Scenario: Solo meets no rock on top of the reef line
- **GIVEN** a 1-player 60 s raft crossing launched with a squall warned on the island to hit 58 s in, two seconds behind the reef line at 56 s
- **WHEN** its plan is rolled
- **THEN** no rolled beat falls after 53 s, the reef line is at 56 s, and the squall hits at 58 s

## ADDED Requirements

### Requirement: A fin is called to whom it concerns
On a route whose riders each ride a board, a fin's call SHALL be read in full only by the rider of the board it circles: its side, to stay on the board, and to hold to shoo it, until it strikes or is shooed. Every other rider on a board SHALL read, for the line's time and no longer, that it is at another board and out of reach from theirs. The boss's pass SHALL be named as hers in both. A client on a board SHALL read neither before the host has said where the fin is. A rider in the water, and a rider of a shared vessel, SHALL read what they did. With exactly 1 player, offline, the rider's board is the one it circles.

#### Scenario: Solo on a board
- **GIVEN** exactly one offline player on a board and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! No te bajes: mantén pa' espantarla.", and holding interact from anywhere on the board shoos it with the player still aboard

#### Scenario: Two boards
- **GIVEN** two riders on a board each and a fin that circles the first one's
- **WHEN** it is called
- **THEN** the first reads its side, and the second "¡Aleta en otra tabla! Desde la tuya no la alcanzas.", for 3 s
