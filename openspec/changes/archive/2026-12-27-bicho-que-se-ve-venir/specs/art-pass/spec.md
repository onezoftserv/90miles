# art-pass

## ADDED Requirements

### Requirement: A theft is seen
What a creature takes off a player SHALL be seen on every peer going from that player's hands to the thief, in the flight of "What is won flies to the hands" but lower, whole to the end and within 0.25 s, and what it carries off SHALL then be drawn on it, whole and in whole pixels: over the claws of a crab, in the mouth of a rat or a dog, in the beak of a bird, where its art entry says. It stays there until the thief is home, has eaten it or drops it; what it took off the ground is picked up where it lies, with no flight. A thief that is killed keeps it until the blow is seen to land, and then it flies out with the rest. A creature whose art entry gives no place for it (the pelican, whose bag shuts on the fish; the remora, under the water) SHALL show the flight only. Which thing it is and whom it came from SHALL come from the host with the creature, only when it changes, and to a friend who joins later too. The rules of the theft are unchanged. The same with exactly 1 player, offline.

#### Scenario: Solo, a raid crab and a coconut
- **GIVEN** one offline player with a coconut in the bag and a raid crab that pinches them
- **WHEN** it takes the coconut
- **THEN** the coconut is seen flying from the player's hands to the crab, and the crab walks home with it over its claws

#### Scenario: Solo, the thief is killed
- **GIVEN** one offline player and a raid crab that carries their coconut home
- **WHEN** they kill it with a machete
- **THEN** the coconut is over its claws until the stroke lands, and then flies out to the ground, and there is never one in both places

#### Scenario: Everybody sees it
- **GIVEN** a host, a client and a raid crab that robs the client
- **WHEN** it walks home
- **THEN** both peers see the same thing over its claws, from the flight on

#### Scenario: Solo, off the ground
- **GIVEN** one offline player and a land crab that comes on a fish somebody left
- **WHEN** it takes it
- **THEN** nothing flies, and the fish goes with the crab

### Requirement: The boa goes round the one it holds
While a hidden ambusher that keeps to its hole holds a player (the boa), it SHALL be drawn round that player, who stands in its coils, sliding there from its hole in three whole-pixel steps within 0.25 s and back the same way when it lets go. Drawing only: its place, its reach and where a blow finds it are its hole's. Every peer draws it by the player it already sees held. One that drags its prey (the crocodile) moves itself and is drawn where it is. The same with exactly 1 player, offline.

#### Scenario: Solo, held from beside the hole
- **GIVEN** one offline player who stands a tile from a boa's hole
- **WHEN** it takes hold of them
- **THEN** within a quarter of a second its coils are round their feet, and the boa's own position has not changed

#### Scenario: Solo, it lets go
- **GIVEN** the same player, held
- **WHEN** they break free
- **THEN** it slides back to its hole and goes under there

### Requirement: Animals on one spot are told apart
The crabs, the rat, the feral and the stray dogs, the hutía, the iguana, the reef and the bull shark, the gulls, the pelican and the frigatebird of one session that stand on the same spot (within 6 px of each other) SHALL be drawn a few whole pixels apart, side by side, the same on every peer: each on the side of the other it stands on, or, where neither is to one side, by their names. They step apart and together a pixel at a time, stay apart until there is a clear gap between them, and never change sides back and forth. What stands over a body and what a blow throws up follow the drawing. Every other animal stays where it is, and so does one of these on a perch or a head and one that holds somebody. Drawing only. The same with exactly 1 player, offline.

#### Scenario: Solo, two raiders of one nest
- **GIVEN** one offline player and a stirred nest that sends out two raid crabs on one path
- **WHEN** both stand before the player on one spot
- **THEN** two crabs are seen, 8 px apart, and their places in the rules are what they were

#### Scenario: Solo, no jitter
- **GIVEN** one offline player and two crabs whose gap wavers between 4 and 9 px for two seconds
- **WHEN** they are drawn
- **THEN** each changes its side offset once at most

## MODIFIED Requirements

### Requirement: Long animals turn
An animal whose frames are 24 px wide or more SHALL turn and not flip: to face the other side it passes through its up or down view, or through a `turn` picture where its sheet has one, and it leaves one view for another only once the new way is clearly the larger, so that one that swims along a diagonal keeps its view. To go from one side straight to the other it SHALL begin to turn only once the new side has lasted 0.12 s, so a facing that goes over and comes back turns nothing. One whose sheet has no up or down view knows only its two sides: a way that grows steeper on the same side turns nothing there and shows no front view. The dogs, the hutía, the rat and the iguana have such a picture for when they stand or go, and El Viejo for when he is seen whole (`hunt_turn`, `return_turn`); no picture of a whole body is shown for one that hides. A sheet with one view only waits a moment between two flips. A shorter animal faces as before, and one that sits on a player's head turns with them at once. Drawing only, the same on every peer and for one offline player.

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

#### Scenario: Solo, a dog of the ring
- **GIVEN** one offline player and a feral dog that circles them, whose way to them passes from mostly sideways to mostly upward and back, always to the right
- **WHEN** it is drawn
- **THEN** its side is drawn on every frame, and its front never

#### Scenario: Solo, a look over the shoulder
- **GIVEN** one offline player and a dog that walks right and faces left for 0.08 s
- **WHEN** it is drawn
- **THEN** it is not seen to turn; and when it goes on to the left it is, once

### Requirement: A bite reaches the one bitten
When a windup of 0.6 or more is let go, or a creature enters a state its entry names as a bite, the drawing SHALL go toward the one it bites until its mouth is on them, at most the entry's `bite_px`, on the frame the peer sees it, with its jaws open, and SHALL be back on its place within 0.3 s. While the host holds the harm of that bite for the line of a guest (creatures-ai "A dodge counts on every line": `windup` stays at 1), the claws or the jaws SHALL stay on the one bitten, for as long as they are still in its reach and for 0.4 s at the most, and go back when the windup is let go of, which comes with the harm: a bite and its hurt are one thing. One who has stepped out of its reach sees it miss and go back at once. The one it bites is the one it is turned to: of the players in its reach the nearest to the way it faces, and a friend who stands nearer elsewhere draws neither its warning nor its bite; an animal that runs in to bite goes for the nearest player. A creature that hides after its bite SHALL then go down behind its water line, or into the ground, and be drawn as its hiding place, slower and paler while it cannot strike again.

#### Scenario: Solo, a moray
- **GIVEN** one offline player beside a moray's hole
- **WHEN** it comes out and bites
- **THEN** its head comes out in steps with the warning, its open jaws reach the player as the damage lands, it slides under, and a second later only its bubbles show, pale until it can strike again

#### Scenario: A bite that was called off
- **GIVEN** a crab whose windup goes from 0.4 to 0
- **WHEN** it is drawn
- **THEN** it lowers its claws and does not go forward

#### Scenario: A guest is pinched
- **GIVEN** a client whose player stands beside a land crab, on a line of 33 ms each way
- **WHEN** the crab's warning is full and the harm comes 0.1 s later
- **THEN** on the client's screen its claws reach the player, are still on them on the frame their health falls, and go back after it

#### Scenario: A guest steps aside
- **GIVEN** the same client, who walks out of the crab's reach as its warning fills
- **WHEN** the claws come out
- **THEN** they close on nobody and go back within 0.3 s, and nothing hangs in the air

#### Scenario: A friend stands nearer
- **GIVEN** a crab between the host's player and a client's, the host's the nearer, that pinches the client's
- **WHEN** it warns, and its harm waits for the client's line
- **THEN** on both screens its claws go to the client's player and stay there; and when that player steps out of reach they go back, though the host's is still in it

#### Scenario: Solo, nothing waits
- **GIVEN** one offline player beside a land crab
- **WHEN** it pinches them
- **THEN** its claws are on them as the harm lands and it is back on its place within 0.3 s

### Requirement: A swing, then its blow
A player's swing SHALL be drawn on every peer in three steps, in time with the body's own swing gesture: what they hold goes back, the stroke crosses at once with the tool at its far end, and a thin trail hangs while the arm comes down. A blade cuts, a spear thrusts and a bare hand jabs, the way the swinger faces or towards what is struck; the tool SHALL be its own icon drawn in quarter turns, with no blurred pixel. The hit itself SHALL be dealt on the host at the press, or, for a swing that found nobody then, as its stroke crosses (player-movement "The attack button"); such a stroke SHALL be turned toward what it struck on every peer whose drawing of that swing is still in its stroke; an arm already on its way down stays as it is. What is seen of it on the creature (its flash, its spark, its squash, the loot flying out, the puff of its death) SHALL wait until the stroke is seen to land, about a tenth of a second; a creature killed by a swing keeps its last frame there until then. A harm that comes from no swing SHALL show at once. A weapon thrown to land SHALL leave the hand once and be drawn flying to where it lies. The same with exactly 1 player, offline.

#### Scenario: Solo, a knife on a shark
- **GIVEN** a 1-player run, offline, with a reef shark in reach
- **WHEN** the player swings and hits
- **THEN** the shark loses its health on that tick, the arm is seen going back, then the stroke, and only then does the spark show over the shark

#### Scenario: No swing under way
- **GIVEN** a solo player who is not swinging
- **WHEN** a trap harms a creature
- **THEN** its flash and spark show at once

#### Scenario: A miss
- **GIVEN** a solo player facing up with nothing in reach
- **WHEN** they swing a machete
- **THEN** the sweep is drawn over their head, going up, and nothing waits for it

#### Scenario: Solo, a stroke that finds its dog late
- **GIVEN** a 1-player run, offline, and a dog that leaps into the player's reach just after they swung to the right, from the left
- **WHEN** the blade crosses
- **THEN** the stroke is drawn to the left, over the dog, with the spark on it
