## ADDED Requirements

### Requirement: What is put in goes out of the hands
What a player puts somewhere SHALL be drawn going out of their hands to the place where it will lie, on every peer: materials into a build site or a raft job, food onto a fire's sticks, the pot onto a fire and what goes into the pot, food onto the drying rack, a stack into the raft's locker, wood into a fire or into the raft's stove, bait into a nasa. Each kind SHALL be drawn once however many go in, one after another a tenth of a second apart, in whole pixels and at its own size, and the body of whoever puts it in SHALL bend, turned to the thing it goes into. The place SHALL show the thing only once it has landed, and only what is really in it; on a build site or a raft job it lands with a small puff of the ground's dust. From a player who faces away from us it SHALL come out from behind their figure. A heavy find goes in from where it lies. The rules have the thing at once, as before, and nothing waits for the picture: what is taken back before it lands is not drawn there. A peer that was not there when it was put in sees it lying there with no flight. All of it is the same with exactly 1 player, offline.

#### Scenario: Solo, the first materials
- **GIVEN** a 1-player run, offline, at the marked raft site with two tubes, four boards and three ropes in the bag
- **WHEN** the player presses on it
- **THEN** the site has them at once and is drawn empty; a tube, a board and a coil fly from the hands one after another, and the tubes, the boards and the ropes are drawn in their places as each lands, with a puff

#### Scenario: Solo, a fish on the fire
- **GIVEN** a solo player beside a lit fire with a raw fish in hand
- **WHEN** they put it on
- **THEN** they bend, the fish flies from their hands to the bar, and the sticks are drawn with it once it lands

#### Scenario: Taken back at once
- **GIVEN** a solo player whose fish is still on its way to the sticks
- **WHEN** they take it off again
- **THEN** nothing is drawn on the sticks

#### Scenario: A client sees the host give
- **GIVEN** a host and a client by the raft's site
- **WHEN** the host puts a board in
- **THEN** on the client the board leaves the host's hands, and lies in the site only once it has landed

#### Scenario: A late joiner
- **WHEN** a client joins after materials went into the site
- **THEN** they lie in it with no flight and no puff

## MODIFIED Requirements

### Requirement: Raft site and raft
The raft build site SHALL show its stage: until half its work, a rope round four stakes with the raft drawn in the sand inside it, a place for each thing it asks for (two tubes, six boards, three ropes), and in those places as many of each thing as have been put in, no more and no fewer (a party's raft asks for more: its first places hold two, one on top of the other, each filled before the next is begun, so an empty place always says that something is missing), each of them there once it has flown in ("What is put in goes out of the hands"), wobbling with the work like the rest of the site; then a half-built frame, which lands under a puff of dust as a finished build does on every peer that saw the stage before it; once built, the raft replaces it. The raft SHALL be one 96×64 sprite set, a home-made balsa of inner tubes, drums, planks and a door under two poles, used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck is gone from the crossing at once and what is drawn is the raft going down ("A broken vessel goes down in stages"). On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none, and a shadow is under its thing in the first frame in which it shows, whatever the work shakes then; the structure itself, its interaction and the crossing deck do not move. On a crossing the deck's picture rides the sea ("The vessel rides the sea"); the deck itself stays on its rect. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Solo, what is still missing
- **GIVEN** exactly one player offline who has put one tube, four boards and one rope in the site
- **WHEN** they come back to it
- **THEN** they see one tube, four boards and one coil of rope in it, and the places of the other tube, two boards and two ropes scratched in the sand

#### Scenario: Two players, six boards are not all
- **GIVEN** a party of two, whose raft asks for eight boards and four ropes, with six boards, two tubes and three ropes in the site
- **WHEN** either of them looks at it
- **THEN** the places of two boards and one rope are still empty, and they fill with the last of each

#### Scenario: Damage states
- **GIVEN** a raft on the crossing at integrity 100
- **WHEN** it drops to 60, to 30 and to 0
- **THEN** the deck shows worn, then breaking, and then no deck, because it sank, its two halves going under where it was

#### Scenario: The hull rests on the sand
- **GIVEN** the sandbar and the coast cay built for one offline player, each with a built raft at its site
- **WHEN** the raft's look is drawn
- **THEN** its frame is moved toward the land beside the site by the art data's offset, the opaque pixels of its bottom rows lie over land cells, and the structure's own position is unchanged

#### Scenario: The shadow follows the stage
- **GIVEN** a solo player's raft site
- **WHEN** it is marked, holds materials, is half built and is built
- **THEN** it has no shadow while marked or holding materials, and the wide shadow under the hull once half built and once it is the raft

#### Scenario: The crossing deck does not move
- **GIVEN** a solo raft crossing
- **WHEN** the deck is drawn
- **THEN** its node stands on the crossing's deck rect exactly as before, with no beach offset, and its picture is moved from there only by the ride's step

#### Scenario: Solo, half way
- **GIVEN** a solo player working the raft's site, a stroke short of half its work
- **WHEN** the work passes half
- **THEN** the half-built raft stands there in a ring of dust as wide as it is, squashed and springing back in its place, with its shadow under it from its first frame

#### Scenario: Half built before you came
- **GIVEN** a raft's site past half its work
- **WHEN** a client joins, or the kept run is gone on with
- **THEN** the half-built raft is there with no puff

### Requirement: Body gestures
Every composed figure SHALL have gestures made from its own frames, in its own skin and clothing colours: blink, look round, work, swing, eat or drink, hurt, talk, cheer, row (from the side, with an oar), sit, nap and carry. While a player stands, walks or runs, their body SHALL show what it does on every peer: a blow that lands on them, a swing, an item taken, eating or drinking, rowing, timed work (a hold, a build, the bench) and a line they say, in that order when two happen at once; a player who does nothing blinks every few seconds and now and then looks round. A body SHALL be drawn turned to what it works on, takes, puts in or swings at, and to the way it faces when a swing hits nothing; at the raft, its site or its mend, which lie long to one side of their cell, it is turned to the nearest point of the middle row of the raft as it is drawn. A body SHALL be seen to work for as long as its work goes on, whatever its player presses, and not at a build that waits for materials or for the strength it asks for. A player at a drum's or a teammate's weight walks with full hands. A gesture the feet hide SHALL end in its own time and not be shown at the next stop. With two crossings under way, each rider SHALL be seen to row on the one they ride. A rider tied to the raft and a player at the dominoes SHALL sit; a player who naps or sleeps outside a bed SHALL sit with their eyes shut. Gestures are drawing only and never move the body. All of it is the same with exactly 1 player, offline.

#### Scenario: A solo player takes a rain catcher down
- **GIVEN** a 1-player run, offline, whose player stands to the right of a rain catcher, facing away from it
- **WHEN** they hold interact on it
- **THEN** their body turns left and shows both hands at work until they let go, and their position does not change

#### Scenario: A swing at nothing
- **GIVEN** a solo player facing left with nothing in reach
- **WHEN** they swing
- **THEN** the arm and what they hold sweep to the left

#### Scenario: A sip on the way
- **GIVEN** a solo player who drinks as they set off
- **WHEN** they walk for a second and a half and stop
- **THEN** they stand still, and do not drink again

#### Scenario: Asleep in a bed
- **GIVEN** a solo player, parched, who sleeps in the family's bed
- **WHEN** their body is drawn
- **THEN** no mark of thirst or hunger shows over the bed, and it is back when they get up

#### Scenario: A client sees the host work
- **GIVEN** a host and a client, the host beside a rain catcher
- **WHEN** the host holds interact on it
- **THEN** the client draws the host with both hands at work, turned to the catcher, and stops when the host lets go

#### Scenario: A player left alone
- **GIVEN** a solo player who presses nothing for a minute
- **WHEN** their body is drawn
- **THEN** it blinks several times, looks round at least once and otherwise stands still, breathing

#### Scenario: A solo player naps
- **GIVEN** a solo player who starts a siesta away from any bed
- **WHEN** their body is drawn
- **THEN** it sits with its eyes shut, and the name tag is over the lowered head

#### Scenario: Every look has every gesture
- **GIVEN** a man, a woman, a boy, a woman with a belly and a uniformed soldier
- **WHEN** their looks are composed
- **THEN** each has every gesture in every facing it is drawn in, with no colour outside the palette, no half-seen pixel, and hands of its own skin

#### Scenario: Solo, before the raft
- **GIVEN** a solo player on the sand south of the raft's site, under the middle of the raft as it is drawn
- **WHEN** they work it
- **THEN** their body is turned up, to the raft, and not sideways to the site's cell

#### Scenario: Two at the raft
- **GIVEN** a host and a client at the two ends of the raft's site
- **WHEN** both work it
- **THEN** on both peers each of them faces the raft, and so the other

#### Scenario: Solo, a job with nothing in it
- **GIVEN** a solo player beside a raft job that has none of its materials, with none in the bag
- **WHEN** they have pressed on it
- **THEN** their body stands with its arms down

#### Scenario: The job goes on by itself
- **GIVEN** a solo player who has begun a mend with every input in
- **WHEN** they let go of the button and stay beside it
- **THEN** the work goes on and their hands go on with it until it is done
