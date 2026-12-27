## ADDED Requirements

### Requirement: A bubble keeps its side and its shape
A speech bubble SHALL choose its side (over its speaker or under them) and the width of its rows while it opens, in its first quarter of a second, and keep both for as long as it shows. For whatever comes near it later it moves by the pixels it needs on its own side. It SHALL change side only when part of it has been out of the picture or behind a window of the HUD for half a second and all of it can be read on the other side; it is then there at once, and does not cross its speaker. The rule holds for exactly 1 player, offline, and each peer decides it for its own screen.

#### Scenario: Solo at sea, the crossing's line comes and goes
- **GIVEN** a solo rider, offline, whose line hangs under them because the crossing's bar and its line are over the raft
- **WHEN** the crossing's line goes, and another comes
- **THEN** the bubble stays under the rider in the same rows until it ends

#### Scenario: Solo walks out of the picture's reach
- **GIVEN** a solo player whose bubble is over them
- **WHEN** they walk to where its rows are cut by the picture's top for longer than half a second
- **THEN** the bubble is under them from one frame to the next, and stays there

### Requirement: Thoughts wait while something hunts
What a player thinks aloud in their turn (the weather, the tide, the island, the wear of what they carry) SHALL wait while something hunts them: an animal within 7 tiles that chases, circles, stalks or strikes, guards who search or chase on their island, or a shark that was called at sea. A talk opened meanwhile holds it back as well (ui-shell "Your own head waits its turn"). It waits 15 s at most and is then not said. A line already up stays. What answers a deed or warns of a danger does not wait. The hurricane's warning and its coming in are such a danger: they are said in their turn, after the line that is up, and no hunt holds them back; that it has passed is a thought. With exactly 1 player, offline, the same.

#### Scenario: Solo, a dog in the way of a thought
- **GIVEN** a solo player, offline, chased by a wild dog
- **WHEN** they would remark on the island's sandbanks
- **THEN** nothing is said until the dog has let go, and then it is, or it is not said at all after 15 s

#### Scenario: Solo, a talk opened before the hunt is over
- **GIVEN** a solo player, offline, whose thought waits for the guards who search the island
- **WHEN** they open a talk with somebody and the guards give up
- **THEN** the thought is not said over the talk, and is said once the talk is closed, or not at all after 15 s

#### Scenario: Solo, the storm comes in on a hunt
- **GIVEN** a solo player, offline, on the hurricane's key with a wild dog after them
- **WHEN** the storm comes in
- **THEN** they say so with the dog there, once what they were saying has been read

### Requirement: What hunts is seen through a bubble
A speech bubble that lies over an animal in a hunt, a guard, or a shark on its pass at sea SHALL be drawn see-through enough to see them, going there and back in steps, and stay readable; at night no more than leaves what is behind it as dark as the night beside it. The marks of "Speech bubbles keep clear of the marks beside them" and the bubble's place do not change by it. With exactly 1 player, offline, the same.

#### Scenario: Solo, the dog behind the words
- **GIVEN** a solo player, offline, whose bubble is on show
- **WHEN** a wild dog that chases them goes behind it
- **THEN** within 0.15 s the dog can be seen through the plate, and the plate is whole again after it has left

### Requirement: The night opens where the bubble is drawn
The part of the night's dark that a speech bubble leaves clear SHALL be where the bubble is drawn in that frame, also while it walks to its place, so no dark lies on its words and no lit hole beside it. With exactly 1 player, offline, the same.

#### Scenario: Solo, a prompt comes under a line at night
- **GIVEN** a solo player, offline, at night with a line over their head
- **WHEN** a prompt comes and the bubble goes up to make room
- **THEN** in every frame of its way the clear part of the dark is under the plate
