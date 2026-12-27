## MODIFIED Requirements

### Requirement: The grave's look
A companion's open grave over a washed-up body SHALL draw the companion's own dead figure, lying as a dead companion lies, its eyes shut, greyed, on the line of the ground; over a body ashore the body itself is the figure. Once dug into, the open pit's look is drawn beside the body, fuller as the work grows, and no part of the body SHALL lie over it, wherever on its tile or beside it the body fell and to whichever side its head is. The pit SHALL be past one end of the body, on the side with the better ground, sand before rock and rock before water, on the right when both are as good, the same on every peer, whoever joins later too; where the body does not reach over the grave's own place, the pit is there. A washed-up body's head SHALL be away from the pit. While the gulls have come, three gulls of the gull's flight frames circle over it. A closed grave SHALL draw the buried cache's mound under its cross. Drawing is client-side and never changes the simulation; no new art is added.

#### Scenario: The gulls drawn
- **GIVEN** an open grave whose gulls have come
- **WHEN** it is drawn
- **THEN** three gull frames circle over the body, and none once the grave is closed

#### Scenario: Solo, a companion washed up
- **GIVEN** a solo run, offline, and a companion whose body has come ashore
- **WHEN** their open grave is drawn
- **THEN** the figure in it is the companion's own dead picture, greyed, with no turn

#### Scenario: Solo, a companion who died ashore
- **GIVEN** a solo player who digs for a companion who fell on the sand, with their head to the left or to the right
- **WHEN** the pit is as wide as it gets
- **THEN** it is beside them, and neither their head nor their feet are over it

#### Scenario: Solo, a companion who fell by the sea
- **GIVEN** a solo player, offline, who digs for a companion on a beach with the water one tile to the right
- **WHEN** the pit is drawn
- **THEN** it is in the sand to the left of the body, whether the sea brought them or they fell there

### Requirement: Whoever lies over water lies in it
A player downed, dragged or dead over water, on an island or off a vessel, SHALL be drawn in it on every peer: the water line crosses the lying figure so that the legs, half the chest and no more than the near cheek are covered and both eyes are not, the shadow goes as soon as they lie in water, and once it is deep enough to float them a ring of foam goes round it and it rises and sinks one pixel as a swimmer does. Who was up when they went down there SHALL go in with one splash; a body first seen lying in the water SHALL not. On sand the tide comes over, the figure SHALL go under step by step as the water rises, and come out as it falls. Which water it is SHALL be read under the figure as it is drawn, also when it lies off its body's place, behind whoever dragged it. At sea there is no shore between the water and a deck: who is hauled aboard while down SHALL be drawn dry on the planks in the frame this peer first hears of it, by their place or by their state, whichever comes first. Getting up in the water is a swimmer's coming up from the first frame, wherever they last stood dry: nobody stands on the water, dives in again or makes another splash, also while the body's own state has not yet said that it swims. Afloat, nothing of the legs nor of a skirt over them SHALL show. Beside a vessel that floats, whoever lies in the water SHALL be drawn off its sides, the whole of them, drifting out to there from where a swimmer holds on, halfway between two boards that float side by side, whoever rides them, and clear of each where the one between them is gone; one who dies there stays there and SHALL not be drawn on the deck. Who died on a deck SHALL lie in the water once it has broken; and whoever a raft that floats again comes up under SHALL lie dry on it, wherever they died. A vessel that breaks lets go of whoever is in the water beside it little by little, with no jump. A companion who dies in water SHALL lie in it in the same way, with the same line, foam and bob and no shadow. What the body does and where it is do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, downed off the beach
- **GIVEN** one offline player swimming off the beach
- **WHEN** they go down there
- **THEN** one splash is thrown up, and they lie with the water over their legs, foam round them and no shadow, their face clear

#### Scenario: The tide comes in
- **GIVEN** a solo player who lies on wet sand at low tide
- **WHEN** the water rises over the sand
- **THEN** the water comes up over the figure step by step, with no splash

#### Scenario: Seen by the other
- **GIVEN** a host and a client, the client's player swimming
- **WHEN** the client's player goes down
- **THEN** both peers draw them in the water, with a splash on each

#### Scenario: One who joins late
- **GIVEN** a host lying in the shallows
- **WHEN** a client joins
- **THEN** the client draws them in the water with no splash

#### Scenario: Solo, raised in deep water
- **GIVEN** one offline player who lies in deep water
- **WHEN** they are raised, and their next step comes some frames later
- **THEN** their head comes up where they lay and they swim, with no jump, no dive and no splash

#### Scenario: Hauled aboard while down
- **GIVEN** two riders on a raft, one of them down in the water
- **WHEN** the other pulls them out
- **THEN** every peer draws them dry on the planks at once, with their shadow, and with no water line or foam

#### Scenario: Left at the edge of the beach
- **GIVEN** a host who drags the client's downed player out of the sea and lets go as soon as their body is on the sand
- **WHEN** both peers draw them, their figure still over the water
- **THEN** both show it lying in the water, and dry once it has been dragged onto the sand

#### Scenario: Solo, down beside the raft
- **GIVEN** one offline player in the water who holds on to the side of the raft
- **WHEN** they go down there, and then die
- **THEN** they drift out until nothing of them is over the hull, with no jump, and are still there once dead, while their body has not moved

#### Scenario: Solo, a companion who dies in the sea
- **GIVEN** a solo player whose companion swims
- **WHEN** the companion dies
- **THEN** they lie in the water with foam round them, their legs under it, and no shadow lies on the sea

#### Scenario: Beside a friend's board
- **GIVEN** three riders on three boards, one of them swimming toward a friend's
- **WHEN** they go down anywhere between two boards that float side by side
- **THEN** every peer draws them in the middle of the water between the two, over neither

#### Scenario: Dead aboard a raft that breaks
- **GIVEN** two riders on a raft, one of them dead on its planks
- **WHEN** it breaks
- **THEN** the dead one lies in the water with foam round them and no shadow, also for a client who joins after it

#### Scenario: A raft that comes up under somebody dead
- **GIVEN** a raft that broke, and a rider who died in the water where its deck was
- **WHEN** a friend makes it float again
- **THEN** the dead one lies dry on its planks, on every peer

### Requirement: The party keeps apart
Companions whose places are within a few pixels of each other SHALL be drawn beside each other, each in a slot that depends on its order in the party, so none hides another, on dry ground only, and at most 14 pixels from its place. They go to the slot and back a pixel at a time. A dead companion SHALL lie at its own place, the same on every peer: it goes back there as it falls, and makes no room for whoever comes near. The place itself, the talk point, the aura and every reach stay where the host has them.

#### Scenario: Three companions, one player
- **GIVEN** one offline player who stands still with Papo, Dayana and Yusnavy in the party
- **WHEN** the three have come as near as they come
- **THEN** each of the three faces can be seen, and the prompt for each is at its own place

#### Scenario: Solo, a friend's body
- **GIVEN** one offline player with a companion who has died on the sand
- **WHEN** another companion comes to stand there, and leaves
- **THEN** the body does not move
