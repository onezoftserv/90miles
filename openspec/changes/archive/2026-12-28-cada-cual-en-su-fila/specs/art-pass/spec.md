## MODIFIED Requirements

### Requirement: A raft ashore is underfoot
A raft, its build site and the other balseros' raft SHALL be drawn over the sand and under every person, creature, item and shadow, so nobody who walks by or over them is hidden. What is built on a beached raft lies on it and under people too, but for what stands up on it: the locker, the stove, the lamp and a job under way SHALL each be drawn in its own row among people, by its foot, over who stands above it and under who stands below, and the locker SHALL open round whoever is behind it, as a tree does. The other balseros' raft SHALL lie on five by three tiles of free ground of their camp with no palm in front of it when the camp has such a place, else as near to that as it has, with nobody standing on it and nothing growing through it. Drawing only; interaction and collisions do not move. The same holds with exactly 1 player, offline.

#### Scenario: A solo player walks behind their raft
- **GIVEN** one offline player and a built raft on the sandbar
- **WHEN** they stand north of it, where its picture is
- **THEN** they are drawn whole, over its boards

#### Scenario: A solo player at the raft's box
- **GIVEN** one offline player and a beached raft with a locker
- **WHEN** they stand right below the box, and then right above it
- **THEN** they are drawn whole before it, and then it opens round them

#### Scenario: A solo player at the raft's lamp
- **GIVEN** one offline player at night and a beached raft whose lamp burns
- **WHEN** they stand right below the lamp, and then right above it
- **THEN** they are drawn whole before it, and then it burns before them

### Requirement: What is won flies to the hands
What a player wins SHALL be drawn flying to their hands on every peer from where it came: a coconut from the crown of its palm, a catch out of the water, what a thing gives when it is used from that thing (off a fire's sticks from where it hung, out of the pot from its mouth, off the rack from its line, never from the logs or the ground under them), what is made from the bench, and an item handed over from the giver's hand to the taker's, who both reach for it. That one SHALL leave from the very place where it was held out ("Giving is seen") and end in the taker's near hand, the one on the giver's side, on the ground and in the water: low between the two and over neither's face, in every frame either in the hand or on its way, and never in both. Whoever walks or runs on as it comes SHALL get it in one go all the same: it never turns back towards the giver, and never grows whole again. Handed to somebody behind the giver in the picture it SHALL go on the far side of the giver. What is thrown and caught SHALL leave the hand that goes back for the throw and end in that near hand too, and whoever catches it SHALL look for it and take it on one side, the one the thrower stands on. What is thrown to somebody who can't catch it lies at their feet, and still comes from the middle of the thrower. At sea the same holds for what is grabbed from the deck, what a swimmer touches, a fish landed at the stern, the fish of a mat of sargassum, the bale, the bottle and what an encounter gives: each SHALL come from where it is drawn floating, off the hull it goes by, off the hook or out of the weed, and SHALL NOT lie on the head of the one who takes it. What is thrown to somebody SHALL find them already turned to it, unless they are on the move: they turn as it leaves the other's hand and reach for it as it comes. The ball caught for an out comes with no side. What is taken again while it is still on its way to where it was put (onto the sticks, the rack or the fire) SHALL turn round in the air: it goes to the hands from where it is by then, or from the hands it has not left yet, nothing of it goes on to its place, and one is seen at every moment, on every peer, whichever comes to a client first, the flight or the state. Each kind of thing SHALL be drawn once however many come, and the bag SHALL have it at once as before. A use that gives nothing SHALL show no flight, what had no room in the bag does not fly but floats, and what goes into no bag, as a plank lashed onto the vessel, does not fly. Solo alternative: nobody hands anything over; the rest is the same with exactly 1 player, offline.

#### Scenario: Solo, a coconut
- **GIVEN** a 1-player run, offline, under a palm with coconuts
- **WHEN** the player climbs it
- **THEN** the coconut is in the bag at once and is drawn coming down from the crown into their hands

#### Scenario: A gift
- **GIVEN** a host and a client standing together
- **WHEN** the host's player hands the client's a coconut
- **THEN** on both peers it leaves the host's hand from where it was held out, ends in the client's hand on that side, and the taker reaches for it

#### Scenario: Handed over on the run
- **GIVEN** a host and a client who run side by side, the client ahead
- **WHEN** the host's player hands the client's a fish and both run on
- **THEN** on both peers it goes after the client and into their hand in one go, in no frame back towards the host

#### Scenario: Two who swap
- **GIVEN** a host and a client who hold something out to each other
- **WHEN** one of the two things is handed over before the other
- **THEN** on both peers it goes under the faces of both, and the other stays in sight in the hand that holds it

#### Scenario: Taken once
- **GIVEN** a solo player beside a coconut on the ground
- **WHEN** they take it
- **THEN** one flight is drawn, not two

#### Scenario: A toss
- **GIVEN** a host and a client three tiles apart, the client looking away
- **WHEN** the host throws them a coconut
- **THEN** on both peers the client's player turns to the host as it leaves the hand, and takes it from that side

#### Scenario: A toss nearly on a diagonal
- **GIVEN** the same two, the client a hair more to the side of the host than above
- **WHEN** the host throws them a coconut
- **THEN** the client's player looks to that side as it leaves, and still to that side as it lands in the hand there

#### Scenario: Solo, a coconut out of the sea
- **GIVEN** a solo player, offline, on a raft with a coconut going by past its side
- **WHEN** they grab it from the deck, or swim and touch it
- **THEN** in the frame it is taken it is still where it floated, and flies from there to their hands

#### Scenario: Solo, a fish at the stern
- **GIVEN** a solo player who brings a fish all the way in on the stern line
- **WHEN** it is landed
- **THEN** it comes out of the water at the stern with a splash and flies to their hands, on the tick the bag has it

#### Scenario: The third one watches
- **GIVEN** a host, a client and another client on one raft
- **WHEN** the first client grabs a jug
- **THEN** all three see it fly from the water to that client's hands

#### Scenario: Solo, off the sticks
- **GIVEN** a solo player beside a fire with two fish on its sticks
- **WHEN** they take them off
- **THEN** in the first frame the fish is where it hung, and goes from there to their hands

#### Scenario: Solo, taken again in the air
- **GIVEN** a solo player whose fish is still on its way to the sticks
- **WHEN** they take it off again
- **THEN** it comes back to their hands from where it was in the air, and no second fish is seen on the way there, on the sticks or on the way back

#### Scenario: A guest takes it again in the air
- **GIVEN** a host and two clients, one of whom has just put a fish on a fire's sticks
- **WHEN** that one takes it off again before it lands
- **THEN** on all three screens one fish is seen, which turns round where that screen has it
