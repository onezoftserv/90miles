## MODIFIED Requirements

### Requirement: Lying pose
A downed, dragged or dead player SHALL be drawn lying on their back along the ground: the whole standing figure turned on its side, face and all, as long as it stands tall, with no pixel of it left out. It is made by a pose rule from the walk frame so every look part follows with no hand-drawn lying cell. The figure SHALL bend at the neck a pixel at a time, the head lower than the chest, and its far foot SHALL lie apart from the near one; what rests on the line the feet had is the head. There SHALL be no empty column between the feet and the crown for any body, hair, hat and clothes, and a lying shadow as long as the figure SHALL take the place of the standing one and show along its near side. The downed pose keeps its breath frame, which lifts the chest and not the head, and its eyes open; dead keeps no breath frame and shuts its eyes. Who sleeps on the ground sits with their own pose; a thing made to lie on may draw its sleeper lying. A peer that first sees them already lying draws them to the right. A solo player sees their own lying pose.

#### Scenario: A solo player is downed
- **GIVEN** a sandbar built for one offline player
- **WHEN** the player is downed
- **THEN** their body plays the lying downed frames, wider than tall, the shadow under it is the lying size, not the 12×7 standing size, and it is seen below the figure

#### Scenario: Every look part lies the same way
- **GIVEN** every look part sheet
- **WHEN** the lying rule is applied per layer and the layers are composited
- **THEN** the result equals the rule applied to the composite

#### Scenario: Head and shoulders are one figure
- **GIVEN** every body, with every outfit, hair and hat it is worn with
- **WHEN** their lying cells are drawn over one another
- **THEN** no column between the feet and the crown is empty

#### Scenario: Nobody is a head in the sand
- **GIVEN** a solo player, offline, on the beach, with any of the bodies
- **WHEN** they are downed
- **THEN** every pixel of their standing front picture is in the lying one, their eyes one over the other in a face that lies with the body

### Requirement: Whoever lies over water lies in it
A player downed, dragged or dead over water, on an island or off a vessel, SHALL be drawn in it on every peer: the water line crosses the lying figure so that the legs, half the chest and no more than the near cheek are covered and both eyes are not, the shadow goes as soon as they lie in water, and once it is deep enough to float them a ring of foam goes round it and it rises and sinks one pixel as a swimmer does. Who was up when they went down there SHALL go in with one splash; a body first seen lying in the water SHALL not. On sand the tide comes over, the figure SHALL go under step by step as the water rises, and come out as it falls. Which water it is SHALL be read under the figure as it is drawn, also when it lies off its body's place, behind whoever dragged it. At sea there is no shore between the water and a deck: who is hauled aboard while down SHALL be drawn dry on the planks in the frame this peer first hears of it, by their place or by their state, whichever comes first. Getting up in the water is a swimmer's coming up from the first frame, wherever they last stood dry: nobody stands on the water, dives in again or makes another splash, also while the body's own state has not yet said that it swims. Afloat, nothing of the legs nor of a skirt over them SHALL show. Beside a vessel that floats, whoever lies in the water SHALL be drawn off its sides, the whole of them, drifting out to there from where a swimmer holds on, and halfway between two boards; one who dies there stays there and SHALL not be drawn on the deck. A companion who dies in water SHALL lie in it in the same way, with the same line, foam and bob and no shadow. What the body does and where it is do not change. The same with exactly 1 player, offline.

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

### Requirement: The grave's look
A companion's open grave over a washed-up body SHALL draw the companion's own dead figure, lying as a dead companion lies, its eyes shut, greyed, on the line of the ground; over a body ashore the body itself is the figure. Once dug into, the open pit's look is drawn beside the body, fuller as the work grows, and no part of a body ashore SHALL lie over it, to whichever side its head is. While the gulls have come, three gulls of the gull's flight frames circle over it. A closed grave SHALL draw the buried cache's mound under its cross. Drawing is client-side and never changes the simulation; no new art is added.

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
