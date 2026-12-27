## ADDED Requirements

### Requirement: What comes over the sea comes from outside the picture
On a crossing whatever comes over the sea or goes away over it, a swell, a cutter, a boat, a rock, driftwood, a mat, a waterspout, flotsam, a thing that floats by, a bird that flies off, SHALL enter over the edge of the picture and leave over it, and SHALL NOT appear or vanish inside it. The edge is the picture's own, for any window, zoom or phone, and not the sea's the rules count by; a kick of the camera does not move it. A fish that leaves the hull (the remora shooed off, the needlefish at daybreak) swims off a few tiles and is gone there: this does not hold for it. When it reaches the vessel, and what can be met, grabbed or touched, do not change. Drawing only; the same with exactly 1 player, offline.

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

### Requirement: The stern line is worked by hand
On every peer, whoever pays out the stern line SHALL be seen casting it, from the timed hold that peer already has: the arm goes back, the float flies out astern and splashes, and the line hangs from the hand. As the line is out the float SHALL run on astern from there to its trailing place in 0.4 s; let go before that and it comes back in. When a fight ends with the line still out, the float SHALL run back out from where it was in half a second. A landed fish SHALL come out of the water at the hook with a splash. While a fish is fought, how far in it is and how far the line is loaded SHALL be drawn over everybody aboard, under the feet of whoever holds the line, or held it last in that fight. Whoever joins finds the line where it is. The holds, their times and the odds do not change. The same with exactly 1 player, offline.

#### Scenario: Solo casts
- **GIVEN** one offline rider at the stern with a fishing line
- **WHEN** they hold interact for the cast
- **THEN** the arm goes back and out, the float splashes astern within the hold, and it runs out to its trailing place with no jump

#### Scenario: Solo reads the strain
- **GIVEN** the same rider with a fish on, standing at the point
- **WHEN** they reel while it runs
- **THEN** both bars show whole at their feet, over the figure

#### Scenario: A client watches the host
- **GIVEN** a host and a client on one raft
- **WHEN** the host casts, fights and lands a fish
- **THEN** the client sees the same arm, the same float, the bars at the host's feet and the fish fly to the host's hands

### Requirement: Over the side they hung on
Whoever climbs aboard, or is pulled, SHALL be drawn climbing over the side they hung on and walking from there to their place, on every peer, whichever of the host's messages comes first: their place or their state. Whoever the host has on a deck that floats SHALL be drawn as aboard, whatever their state still says. Whoever it has in the water SHALL be drawn as a swimmer, however hard they swim at the hull and however late or bunched their steps reach the host: no climb SHALL begin, the way back aboard, their own prompt and a teammate's hold on them, SHALL stay offered, and on every guest's screen the hull SHALL hold them at its side. The same with exactly 1 player, offline.

#### Scenario: The place comes first
- **GIVEN** a client that sees a rider hang at the raft's east side
- **WHEN** it is told their place on the deck some frames before it is told they are aboard
- **THEN** they climb over the east side and walk in, and are in no frame a swimmer in the planks

#### Scenario: A guest swims at the hull on a slow line
- **GIVEN** a guest in the water at the raft's side whose steps take 0.15 s to reach the host
- **WHEN** they keep the stick toward the raft
- **THEN** on their own screen they stay in the water at its side, with the prompt to climb aboard, until the host has them aboard, and in no frame inside the planks

#### Scenario: The third one watches a swimmer
- **GIVEN** a host and two guests, the first in the water swimming at the hull, their steps reaching the host eight at a time
- **WHEN** the second guest holds on to pull them in
- **THEN** on the second guest's screen the first is in the water in every frame, and the hold is not broken off

#### Scenario: Solo
- **GIVEN** one offline rider at the raft's side
- **WHEN** they climb aboard
- **THEN** they come over that side

## MODIFIED Requirements

### Requirement: What goes over the side is seen to go
What a rider throws over, or lets go of as they fall in, SHALL fly out of their hands in an arc to where it floats, in 0.36 s, over the deck and whoever stands on it, and throw up the water where it falls. It SHALL start at the hands where they are drawn in that frame, also when a swell has put the body over the far side already. Afloat it SHALL be drawn down to its water line with a ring round it. Through its last 2 s it SHALL go under in whole pixels until nothing is left, and never blink. It SHALL follow the crossing's clock, so every peer draws the same and one who comes later finds it afloat. When and by whom it can be taken does not change. Solo the same.

#### Scenario: Solo, making room
- **GIVEN** a solo player, offline, on the raft with a full bag
- **WHEN** they throw a coconut over the side
- **THEN** it flies astern, splashes, floats in a ring and, if nobody takes it, sinks little by little

#### Scenario: Solo, thrown in with a coconut in hand
- **GIVEN** a solo player, offline, on the west side of the raft with a coconut in hand
- **WHEN** a swell from the west throws them over the east side
- **THEN** the coconut leaves their hands on the west side, and not the water on the east

### Requirement: The big swell's crest
The big swell SHALL be drawn as a breaking wave the whole height of the picture, foam behind it and its dark face the way it goes, with no gap along its lip. It SHALL come in from beyond the picture's edge on its side, whatever the window's size, the zoom or the phone, with no pixel of it in the picture in the frame it is called. Its lip SHALL be at the deck's near side as the swell lands. After that it SHALL roll on the same way at the same pace, under the vessel and thinner past it, until no part of it is in the picture, also when another is called meanwhile. The vessel rises on it, rolls over it and settles behind it ("The vessel rides the sea"), and the sea slides to where the shove has put the vessel in 0.6 s, not in one frame. Drawing only: when it lands and whom it throws are the crossing's. With exactly 1 player, offline, it is the same.

#### Scenario: One comes from the west at a lone rider
- **GIVEN** one offline player on a raft and a swell called from the west
- **WHEN** it comes, lands and passes
- **THEN** a wave facing east reaches the deck's west side as the raft is shoved, goes on under the deck, thinner, and leaves over the picture's east edge, the raft up on it by 7 pixels at most, its west side up first, and level again behind it

#### Scenario: Solo, its first frame
- **GIVEN** one offline player on a raft
- **WHEN** a swell is called
- **THEN** no part of the crest is in the picture yet, and in each frame after it has moved by a few pixels

### Requirement: What is won flies to the hands
What a player wins SHALL be drawn flying to their hands on every peer from where it came: a coconut from the crown of its palm, a catch out of the water, what a thing gives when it is used from that thing, what is made from the bench, and an item handed over from the giver's hands to the taker's, who both reach for it. At sea the same holds for what is grabbed from the deck, what a swimmer touches, a fish landed at the stern, the fish of a mat of sargassum, the bale, the bottle and what an encounter gives: each SHALL come from where it is drawn floating, off the hull it goes by, off the hook or out of the weed, and SHALL NOT lie on the head of the one who takes it. Each kind of thing SHALL be drawn once however many come, and the bag SHALL have it at once as before. A use that gives nothing SHALL show no flight, what had no room in the bag does not fly but floats, and what goes into no bag, as a plank lashed onto the vessel, does not fly. Solo alternative: nobody hands anything over; the rest is the same with exactly 1 player, offline.

#### Scenario: Solo, a coconut
- **GIVEN** a 1-player run, offline, under a palm with coconuts
- **WHEN** the player climbs it
- **THEN** the coconut is in the bag at once and is drawn coming down from the crown into their hands

#### Scenario: A gift
- **GIVEN** a host and a client standing together
- **WHEN** the host's player hands the client's a coconut
- **THEN** on both peers it flies from hand to hand and the taker reaches for it

#### Scenario: Taken once
- **GIVEN** a solo player beside a coconut on the ground
- **WHEN** they take it
- **THEN** one flight is drawn, not two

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
