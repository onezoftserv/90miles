## MODIFIED Requirements

### Requirement: A swing, then its blow
The swing of a player on their feet SHALL be drawn on every peer in three steps, in time with the body's own swing gesture: what they hold goes back, the stroke crosses at once with the tool at its far end, and a thin trail hangs while the arm comes down. The tool and its trail SHALL be seen only while the body that swings is: when a blow, a fall or anything else takes the body out of the swing, both end in that frame. A blade cuts, a spear thrusts and a bare hand jabs, the way the swinger faces or towards what is struck; the tool SHALL be its own icon drawn in quarter turns, with no blurred pixel. The hit itself SHALL be dealt on the host at the press, or, for a swing that found nobody then, as its stroke crosses (player-movement "The attack button"); such a stroke SHALL be turned toward what it struck on every peer whose drawing of that swing is still in its stroke; an arm already on its way down stays as it is. What is seen of it on the creature (its flash, its spark, its squash, the loot flying out, the puff of its death) SHALL wait until the stroke is seen to land, about a tenth of a second; a creature killed by a swing stays as it was seen until then ("A death is seen"). A guest whose own screen showed a miss SHALL see the same as soon as the host says that it struck. A harm that comes from no swing SHALL show at once. A weapon thrown to land SHALL leave the hand once and be drawn flying to where it lies. The same with exactly 1 player, offline.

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

#### Scenario: Solo, struck as they strike
- **GIVEN** a solo player in the middle of a swing
- **WHEN** a dog's bite bends their body
- **THEN** the blade and its trail are gone in the same frame, and the swing's own hit still counts

#### Scenario: A guest's copy was out of reach
- **GIVEN** a client who swings at a dog that their own screen shows a step too far, and that the host has in reach
- **WHEN** the host says that it was killed
- **THEN** the dog stands on the client's screen until the client's own stroke lands, and then falls

### Requirement: A death is seen
A killed creature, the very one the host killed and no neighbour of its kind, SHALL leave its picture on every peer: white for 0.05 s, knocked away from the nearest player with a hop, on its back on the ground, or as its own picture of a death has it lie ("Animals have a picture for their moments"), and gone in three steps within a second. A creature of the sea SHALL turn or float up and go under behind its water line, unless it dies on dry ground, where nothing splashes or floats; a boss SHALL take a second and a half to go down, with three bursts of dust or water; a nest, a swarm and a creature with no frames leave only the puff. The picture SHALL be nothing the rules can find, the loot SHALL lie where it always does, and at most eight SHALL lie at once. One killed by a swing stands as it was until the stroke is seen to land (las-manos-en-la-obra), and falls then.
"As it was" is to the pixel (cada-golpe-a-su-tiempo): the picture it had, looking the same way, as low, as pale and as deep under the water, a shark's pass at sea as the pass drew it, with its warning, its mood, its net and its blood over it. The first picture of its end, its white and the puff SHALL come in one frame, the one in which the stroke lands, and what was over it goes in that frame. A swarm and any other that leaves only the puff SHALL stand there until then too. What is see-through round a living creature (leaves, a trunk, a wall) SHALL stay so round one that is still drawn. A swing whose swinger is gone, or a frame longer than the swing, lets it fall at once; one whose blade is hidden because its body was struck still lands in its time. One that no swing killed SHALL fall in the first frame.

#### Scenario: Two crabs side by side on a client
- **GIVEN** a client whose picture of two crabs is a tenth of a second old
- **WHEN** the host kills one of them where the client still has the other
- **THEN** the client sees that one fall and the living one stays in sight

#### Scenario: Solo, a crab is killed
- **GIVEN** one offline player with a machete beside a land crab
- **WHEN** the crab's last health goes
- **THEN** the crab is seen knocked over away from the player with dust as it lands, its meat lies where it died, and nothing of the picture is left a second later

#### Scenario: Solo, the stroke and then the fall
- **GIVEN** one offline player beside a crab with its last health
- **WHEN** they swing at it
- **THEN** it is dead at once, and what is seen of it stands until the stroke crosses, and then falls

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on and one player
- **WHEN** they kill a crab
- **THEN** it falls the same and is never drawn white

#### Scenario: Everybody sees it
- **GIVEN** a host and a client beside a crab
- **WHEN** the host kills it
- **THEN** the client sees it fall and fade too

#### Scenario: Solo, a moray in its hole
- **GIVEN** one offline player beside a moray that is under the water, with its last health
- **WHEN** they swing at it
- **THEN** nothing of it comes out of the water until the stroke lands, and then it is seen white and struck

#### Scenario: Solo, a trap
- **GIVEN** one offline player who does not swing
- **WHEN** a rat bleeds to death
- **THEN** it falls in the first frame

#### Scenario: Solo, a rat behind a palm
- **GIVEN** one offline player and a rat behind a palm that has opened round it
- **WHEN** they kill it
- **THEN** the palm stays open until nothing of the rat is drawn

### Requirement: A theft is seen
What a creature takes off a player SHALL be seen on every peer going from that player's hands to the thief, in the flight of "What is won flies to the hands" but lower, whole to the end and within 0.25 s. A thief that steals beside its nest is home before that: the thing SHALL fly on to where the thief went in, and be seen half in there for 0.08 s, also when the thief was gone before the theft was drawn. What a thief carries off SHALL from the flight on be drawn on it, whole and in whole pixels: over the claws of a crab, in the mouth of a rat or a dog, in the beak of a bird, where its art entry says. It stays there until the thief is home, has eaten it or drops it; what it took off the ground is picked up where it lies, with no flight. A thief that is killed keeps it until the blow is seen to land, and then it flies out with the rest; one killed while the thing is still in the air drops it with the blow, too. It SHALL leave the thief in the same frame in which it is first seen on its way to the ground, so that no frame shows two of it or none, whatever the length of the frames. A creature whose art entry gives no place for it (the pelican, whose bag shuts on the fish; the remora, under the water) SHALL show the flight only. Which thing it is and whom it came from SHALL come from the host with the creature, only when it changes, and to a friend who joins later too. The rules of the theft are unchanged. The same with exactly 1 player, offline.

#### Scenario: Solo, a raid crab and a coconut
- **GIVEN** one offline player with a coconut in the bag and a raid crab that pinches them
- **WHEN** it takes the coconut
- **THEN** the coconut is seen flying from the player's hands to the crab, and the crab walks home with it over its claws

#### Scenario: Solo, the thief is killed
- **GIVEN** one offline player and a raid crab that carries their coconut home
- **WHEN** they kill it with a machete
- **THEN** the coconut is over its claws until the stroke lands, and then flies out to the ground, and in no frame are there two of it or none

#### Scenario: Everybody sees it
- **GIVEN** a host, a client and a raid crab that robs the client
- **WHEN** it walks home
- **THEN** both peers see the same thing over its claws, from the flight on

#### Scenario: A friend's blow beside it
- **GIVEN** a thief with a coconut that one player has just killed
- **WHEN** a friend's blow at another one a hand's breadth away is still to land
- **THEN** the dead thief stands with the coconut until that one lands too, and only then the coconut is seen to fly out

#### Scenario: Solo, off the ground
- **GIVEN** one offline player and a land crab that comes on a fish somebody left
- **WHEN** it takes it
- **THEN** nothing flies, and the fish goes with the crab

#### Scenario: Solo, beside the nest
- **GIVEN** one offline player with a coconut who runs past a crab nest
- **WHEN** a crab pinches them within a step of the nest and is home at once
- **THEN** the coconut is seen flying from the player's hands into the mouth of the nest, and is gone there

#### Scenario: Everybody sees it go in
- **GIVEN** a host, a client and a crab that robs the client beside its nest
- **WHEN** the crab is gone on both screens
- **THEN** on both the coconut flies on to the nest
