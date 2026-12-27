## MODIFIED Requirements

### Requirement: Swimmers at the water line
A swimming or floating player in water too deep to stand in SHALL be drawn sunk so the water line lies on the feet line, with the rows above it at full opacity and the rows below it not drawn, an animated ripple ring (a dashed light oval wider than the shoulders) round the body at the line, and no drop shadow; a moving swimmer's arms reach over the water in turn, and one who holds still treads water in place, but for one who keeps up with a vessel ("A swimmer keeps up with the vessel"); a diving player SHALL duck under the line and then show only a small ripple ring where they are. In the shallows off a beach the figure stands ("Wading"). A solo swimmer looks the same, and teammates see the same ring.

#### Scenario: Swim and dive
- **GIVEN** a solo player swimming in deep water
- **WHEN** they swim, then dive
- **THEN** while swimming only their upper body is drawn, the ripple ring marks the line and no shadow is drawn; while diving, once they have ducked, only the dive ripple ring is drawn

#### Scenario: The line is a cut, not a painted row
- **GIVEN** a solo player built for one offline player, swimming
- **WHEN** their frame is drawn through the player material
- **THEN** no texel on the water line is turned to the foam colour, every row below the line is clear, and the ring is its own sprite drawn under the body sprite

#### Scenario: A swimmer bobs
- **GIVEN** the composed look of slot 0
- **WHEN** its two swim frames of a facing are compared above the water line
- **THEN** they differ, and the swim head anchor is the same as before

#### Scenario: A solo swimmer's arms
- **GIVEN** a solo player swimming east
- **WHEN** they swim for a second and then stop
- **THEN** one arm and then the other reaches ahead and enters the water, and when they stop they tread water where they are

### Requirement: The fin stays off the deck
While a crossing shark is warned beside a vessel, circles it, rushes it, strikes it or leaves, every pixel its frames draw above the water line SHALL lie outside each intact deck's and board's rect and inside the crossing's sea, but while it is so far under that it is all but out of sight. The body under the line is drawn under the deck, so the boards hide what passes below them. Art never moves the shark: the rules' own shark, its shoo point and its strike are where and when they were, and the drawn one keeps within reach of that place on the side its pass names. A solo crossing looks the same.

#### Scenario: A solo raft crossing's shark pass
- **GIVEN** a 1-player raft crossing, offline, whose shark pass names the east side
- **WHEN** the shark is drawn on every frame from its warning to its retreat
- **THEN** the box of its frame's drawn pixels above the line, where it is drawn, never overlaps the deck's rect and stays inside the sea's rect, and the rules' shark has not moved for it

#### Scenario: A solo board crossing's shark pass
- **GIVEN** a 1-player board crossing, offline, whose shark pass comes
- **WHEN** the shark is drawn from its warning to its retreat
- **THEN** its drawn box above the line never overlaps any intact board's rect

#### Scenario: Between two boards
- **GIVEN** a board crossing with four boards in a row and a pass at the second
- **WHEN** the shark is drawn
- **THEN** it swims up and down the water between two boards and its box touches neither

### Requirement: El Tigre reads as the boss
El Tigre SHALL be drawn from frames of its own, not the reef shark's: larger than the reef shark's, with `idle`, `idle_up`, `idle_down`, `move_side`, `move_up`, `move_down` and a `strike` that plays once as it turns away, cut at the water line with no shadow. On a crossing whose shark pass is the boss's, the shark drawn SHALL be El Tigre too, on every peer, while the rules' shark, its times and its harm stay the pass's own.

#### Scenario: El Tigre against the reef shark
- **GIVEN** El Tigre and a reef shark
- **WHEN** their frames are compared
- **THEN** El Tigre's come from a different file, its idle frame is wider, and its art entry plays `strike` once on entering `retreat`

#### Scenario: A lone rider meets the tiger at sea
- **GIVEN** one offline player on a raft whose shark pass is the boss's
- **WHEN** the pass is warned, strikes and leaves
- **THEN** what is seen is El Tigre, from her first ripple to her last

## ADDED Requirements

### Requirement: Into the water and out of it
A player's body that goes into the water or comes out of it SHALL be seen to go: the figure is drawn, in whole pixels, on its way from where it was last drawn to where the body already is, wherever the rules have put that body meanwhile, and the body itself is never moved or held. Who pushes at the edge of a deck totters over that edge with their arms up, on their own screen and on the host's, the two that know of the push. From a deck or a cliff the figure goes in an arc, through the water line with a splash, out of sight, and its head comes up again and bobs; from a vessel that has broken it drops where it stands; from ground beside deep water it steps off. A swimmer who climbs aboard, or is pulled out, hangs on the side and pulls while the hold runs, and once aboard is drawn getting its chest and a knee over the edge and walking to its place, quicker if the player already moves, and it drips for a while. A diver ducks under with a ring; one who goes in with the dive held still goes over the edge first, and stays under. Whoever is downed in the water goes down where they are, with no fall as on land. A body first seen where it is, one put there from afar and one that was lying is drawn as it is, with no fall, climb or splash. But for the totter every peer sees it from what it already has, nothing is sent, and one offline player sees all of it.

#### Scenario: Solo, over the edge and back
- **GIVEN** one offline player on a raft
- **WHEN** they are thrown in, and later climb back
- **THEN** the drawn figure moves no more than a few pixels between two frames on both ways, one splash is thrown up where it goes in, its head comes up once, and at the end it stands exactly on its body

#### Scenario: The body is where the rules put it
- **GIVEN** a solo player falling off a raft
- **WHEN** any frame of the fall is drawn
- **THEN** the body's position is the one the crossing gave it at the first step

#### Scenario: A client sees the host go over
- **GIVEN** a host and a client on one raft
- **WHEN** the host is thrown in and climbs back
- **THEN** both peers see the same moments of the fall and the climb, in the same order

#### Scenario: Over the edge it came to
- **GIVEN** a solo rider who climbs aboard, whose place is in the middle of the deck
- **WHEN** they get their knees on the planks
- **THEN** they kneel at the vessel's edge as it is drawn, past the deck the rules count by, and walk from there to their place

#### Scenario: Told before it is seen
- **GIVEN** a client that is told a teammate swims a moment before that teammate is drawn off the rock they stood on
- **WHEN** they are drawn over the water
- **THEN** they are seen stepping off and splashing in, as on the host

#### Scenario: One who joins late
- **GIVEN** a host who swims off an island
- **WHEN** a client joins and first sees them
- **THEN** the client sees a swimmer, and no splash

#### Scenario: The raft goes from under a lone rider
- **GIVEN** one offline player on a raft that breaks
- **WHEN** it breaks
- **THEN** the figure goes straight down where it stands and comes up swimming

### Requirement: Wading
Off a beach a player's figure SHALL stand in the shallows on its feet, walking as it moves, cut at the water line, deeper the farther it is from dry ground, by a table in `water_tuning.tres`, and SHALL become a swimmer only where the table ends. Where deep water lies right off the sand the way down is short but still a way down. The depth changes step by step and never in one jump, a ring opens at each foot, and the figure drips when it is out. The head anchor follows the head, and what the hands hold or do is as low as the figure stands. What the player can do, the noise they make and what they spend are the swimmer's, as before. A solo player wades the same.

#### Scenario: Solo, into the sea and out
- **GIVEN** one offline player on a beach with shallows and then deep water east of it
- **WHEN** they walk east into the deep and back
- **THEN** the figure stands and walks while the water rises on it from the ankles to the chest, then swims, and comes out the same way, with no plunge

#### Scenario: A client sees the host wade
- **GIVEN** a host and a client on one island
- **WHEN** the host walks into the shallows
- **THEN** the client sees them to the knees and on their feet before it sees them swim

#### Scenario: Off a rock
- **GIVEN** a solo player on a rock beside deep water
- **WHEN** they step off it
- **THEN** they go in with a small splash and come up swimming

### Requirement: A swimmer keeps up with the vessel
On a crossing a player in the water who gives no way to go SHALL be drawn swimming to keep up: facing ahead, stroking, with a wake that the sea draws out behind them. One in a tube is drawn in it, kicking up foam. A companion in the water beside a vessel strokes too, each out of step with the next. Off a crossing a swimmer who holds still treads water. Solo it is the same.

#### Scenario: A lone rider overboard
- **GIVEN** one offline player thrown in from a raft, who touches nothing
- **WHEN** half a second has gone by
- **THEN** they are drawn facing ahead and stroking, with a wake behind them, and their body has not moved for it

#### Scenario: A companion beside a broken raft
- **GIVEN** a solo player whose companion is aboard a raft that breaks
- **WHEN** the companion is drawn in the water
- **THEN** its arms go through every frame of a stroke

### Requirement: The raft's ropes ride with it and are pulled by hand
The ropes at a raft's sides SHALL be drawn on the planks they are tied to, bar and all: they rise and dip with them while the place a player presses stays where the rules have it. Who pulls one SHALL be seen working at it with both hands, facing it, for as long as they hold it, on every peer. The rope's loops SHALL straighten in steps as it is pulled, giving a pixel at each tug, and lie still when nobody pulls. Solo it is the same.

#### Scenario: One player tightens a rope
- **GIVEN** a solo player beside a slack rope
- **WHEN** they hold interact on it
- **THEN** their figure works with its hands toward the rope, the loops straighten step by step, and the body has not moved

#### Scenario: A rope left half pulled
- **GIVEN** a rope pulled half way
- **WHEN** the player lets go
- **THEN** it stays as straight as it was and lies still, and their hands are free

### Requirement: A shark's pass is seen
A crossing's shark pass SHALL be drawn from its warning to its end as one shark, on every peer, from the crossing's clock, its plan and the place it already sends: it comes up from astern, swims round off the side the pass names, draws back, rushes, and has its jaws on the hull it strikes at the instant of the strike; then it sinks away, comes round once more and goes. When the pass takes a swimmer it goes under before the strike and comes up with its jaws on them. A shark that is sent off turns at once and flees, sinking, and strikes nothing. It turns through its other view and never jumps from one place to another. The choreography SHALL hold for an animal of any length and any count of strike frames, both read from its frames. One whose prey changes on the way (a swimmer who gets out, a hull that sinks) swims over to the new one and is on time. In a row of boards its jaws are on the board that the strike took, though it was warned at another. Marks that hang on the pass's creature follow the shark that is seen, a blow lights it up, and one that is killed is gone from its pass and lies where it was seen; the tiger, whose pass goes on all the same, swims on. One who joins in the middle sees the middle; one who learns of it after it bit a swimmer is shown no strike. Solo it is the same.

#### Scenario: A lone rider's raft is struck
- **GIVEN** one offline player on a raft with a shark pass at 12 s on the east side
- **WHEN** the crossing runs to 18 s
- **THEN** one shark is seen from its first ripple to its last, its jaws are on the east side of the hull, as it is drawn, at 12 s, and in no frame does it leap

#### Scenario: At a swimmer
- **GIVEN** a solo player who bleeds in the water beside their raft as a pass strikes
- **WHEN** it strikes
- **THEN** the shark goes under, comes up beside them turned to them, and its jaws are on them at the strike

#### Scenario: Sent off
- **GIVEN** a solo rider who shoos the shark before it strikes
- **WHEN** it is shooed
- **THEN** it turns away from the hull and is out of sight within a second, and no bite is seen

#### Scenario: Killed before it strikes
- **GIVEN** a solo rider who kills the shark of a warned pass
- **WHEN** it dies
- **THEN** its body lies on the water where the shark was seen, and no other shark goes on with that pass

#### Scenario: The turn has passed to the next board
- **GIVEN** a pass warned at one board of a row, and a rock that hits that board before it strikes
- **WHEN** the shark strikes the next board
- **THEN** its jaws, its splash and its sound are at the board that lost integrity

#### Scenario: Host and client see the same strike
- **GIVEN** a host and a client on one crossing
- **WHEN** a pass comes and strikes
- **THEN** both see the same part of it at the same moment and one bite each, and one who learns of the pass only when it is over sees none

### Requirement: A hunter strikes with its body
A shark that hunts swimmers off an island (the reef shark, the bull shark, El Tigre) and the hammerhead of a crossing SHALL be drawn turning to its prey and drawing back in the last of its windup, then rushing, so that at the strike its jaws are on the swimmer and its body is beside them, turned to them; it holds, and swims back to where the rules have it, never a tile in one frame. Of several swimmers it turns to the one it circles, never to the dead or the taken, and it comes up on the side with water for the whole of its body. A windup that is let go of shows no bite. It is drawn from the synced place, windup and state, so a client sees it too, and it never moves the creature. A crossing's hammerhead swims under the vessel's planks, never across them. One offline player sees the same.

#### Scenario: Solo, bitten off a beach
- **GIVEN** one offline player who bleeds in the water with a reef shark circling
- **WHEN** it strikes
- **THEN** in that same step its jaws are drawn on the player, the shark on the side it came from and turned to them, and before and after it is drawn within a few pixels of the frame before

#### Scenario: Out of the water in time
- **GIVEN** a solo player who leaves the water in the last half second of the windup
- **WHEN** the shark lets go
- **THEN** it swims back to its way and nobody is bitten

#### Scenario: The hammerhead and the raft
- **GIVEN** a solo rider overboard beside a raft with a hammerhead about
- **WHEN** it circles them
- **THEN** it passes under the raft, and at its strike it is beside the swimmer

### Requirement: Long animals turn
An animal whose frames are 24 px wide or more SHALL turn and not flip: to face the other side it passes through its up or down view, or through a `turn` picture where its sheet has one, and it leaves one view for another only once the new way is clearly the larger, so that one that swims along a diagonal keeps its view. The dogs, the hutía, the rat and the iguana have such a picture for when they stand or go, and El Viejo for when he is seen whole (`hunt_turn`, `return_turn`); no picture of a whole body is shown for one that hides. A sheet with one view only waits a moment between two flips. A shorter animal faces as before, and one that sits on a player's head turns with them at once. Drawing only, the same on every peer and for one offline player.

#### Scenario: Solo, a shark comes about
- **GIVEN** a solo player watching a reef shark that swims east
- **WHEN** it turns west
- **THEN** its up or down view is seen between its two sides

#### Scenario: Along a diagonal
- **GIVEN** a shark whose way wavers round 45 degrees
- **WHEN** it is drawn for a second
- **THEN** its view does not change

#### Scenario: A sheet with a turning picture
- **GIVEN** an animal whose frames have a `turn` animation
- **WHEN** it turns
- **THEN** that picture is shown, with no script edited

### Requirement: The patrol's boats are seen from the side they show
The coast guard's launch and the jet ski SHALL be drawn from the stern while they head up the picture and from the bow while they head down it, and from the side otherwise. One that turns right round SHALL be seen from an end for 0.4 s between its two sides. Its position, its searchlight and its rules stay as they are, and the drawn hull lies on the boat's position in every view. Drawing only, the same on every peer and for one offline player.

#### Scenario: Solo, the lap goes round the point of the island
- **GIVEN** a solo player on the beach and the launch on its lap
- **WHEN** it turns north along the coast
- **THEN** its stern and the wash behind it are seen, not its side sliding up the picture

#### Scenario: It turns back
- **GIVEN** a launch that heads east
- **WHEN** it turns west
- **THEN** its bow is seen for 0.4 s before its other side

### Requirement: What stands off the screen is drawn less often
On each peer, a structure (a palm, a fire, a rain catcher, a raft and its site) on the screen or within 96 px of it SHALL have its look worked out every frame. One farther away SHALL have it worked out at least every 0.15 s, and its first frame SHALL be drawn wherever it is. A tall picture that turns see-through round whoever is behind it SHALL look for them only while some of it is on the screen, and SHALL be open in the frame it comes onto it. The same with one offline player and with four.

#### Scenario: Four players at sea
- **GIVEN** four players on a raft half way across, and the island they left out of the picture
- **WHEN** a frame is drawn
- **THEN** its huts look for nobody behind them, and its palms and fires wait their turn

#### Scenario: Solo, back to the hut
- **GIVEN** one offline player who comes back to a hut with a crab behind it
- **WHEN** the hut comes onto the screen
- **THEN** it is open round the crab in that frame

### Requirement: What goes over the side is seen to go
What a rider throws over, or lets go of as they fall in, SHALL fly out of their hands in an arc to where it floats, in 0.36 s, over the deck and whoever stands on it, and throw up the water where it falls. Afloat it SHALL be drawn down to its water line with a ring round it. Through its last 2 s it SHALL go under in whole pixels until nothing is left, and never blink. It SHALL follow the crossing's clock, so every peer draws the same and one who comes later finds it afloat. When and by whom it can be taken does not change. Solo the same.

#### Scenario: Solo, making room
- **GIVEN** a solo player, offline, on the raft with a full bag
- **WHEN** they throw a coconut over the side
- **THEN** it flies astern, splashes, floats in a ring and, if nobody takes it, sinks little by little

### Requirement: A raft in tow goes down with its boat
When a boat breaks that a player has seen towing the party's raft, that player's screen SHALL not lose the raft in a frame: it stays where it lay for 0.9 s while its two ropes shorten, dragged down after the boat, then goes under by one end in 1.6 s, and the water boils where it went. It is drawing only: the raft is lost in the instant the boat breaks, and nobody can climb onto it. A player who comes in after that sees none of it. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, the launch breaks with the raft astern
- **GIVEN** exactly one player, offline, in the mended launch with their raft in tow
- **WHEN** the launch breaks
- **THEN** the launch goes down, the raft is dragged under behind it, both are gone in under three seconds, and no raft lies on the next island
