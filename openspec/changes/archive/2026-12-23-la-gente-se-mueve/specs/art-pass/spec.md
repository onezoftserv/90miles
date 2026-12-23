## ADDED Requirements

### Requirement: Body gestures
Every composed figure SHALL have gestures made from its own frames, in its own skin and clothing colours: blink, look round, work, swing, eat or drink, hurt, talk, cheer, row (from the side, with an oar), sit, nap and carry. While a player stands, walks or runs, their body SHALL show what it does on every peer: a blow that lands on them, a swing, an item taken, eating or drinking, rowing, timed work (a hold, a build, the bench) and a line they say, in that order when two happen at once; a player who does nothing blinks every few seconds and now and then looks round. A body SHALL be drawn turned to what it works on, takes or swings at, and to the way it faces when a swing hits nothing. A player at a drum's or a teammate's weight walks with full hands. A gesture the feet hide SHALL end in its own time and not be shown at the next stop. With two crossings under way, each rider SHALL be seen to row on the one they ride. A rider tied to the raft and a player at the dominoes SHALL sit; a player who naps or sleeps outside a bed SHALL sit with their eyes shut. Gestures are drawing only and never move the body. All of it is the same with exactly 1 player, offline.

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

## MODIFIED Requirements

### Requirement: Player poses
A player SHALL be drawn in the pose for the state every peer already receives: idle, walk (6 frames), run (6 frames of its own, leaning into the way they go), crouch (also used while crawling), swim (4 frames, an arm forward and then the other) and float (treading water when they hold still), dive, sitting, asleep, downed, dragged (the downed frames, facing the drag) and dead. The steps of a walk SHALL keep pace with the body: slower when it moves slower. Every peer picks the same pose from the host's movement, stealth, rest and downed states, and the owning client from its predicted state. A solo player sees their own poses.

#### Scenario: Poses follow the replicated state
- **GIVEN** a host and one client, the client's player swimming
- **WHEN** the client's player dives, surfaces, crouches on the beach and is then downed
- **THEN** both peers draw it in the dive, swim, crouch and downed poses in that order

#### Scenario: Dead is not downed
- **GIVEN** a solo player whose last stand ends in death
- **WHEN** their body is drawn
- **THEN** it shows the dead pose, which has no breathing frame, not the downed pose

#### Scenario: A slow walk steps slowly
- **GIVEN** a solo player dragging a drum at half their walking speed
- **WHEN** they walk
- **THEN** their legs step at half the rate of a free walk

### Requirement: Swimmers at the water line
A swimming or floating player SHALL be drawn sunk so the water line lies on the feet line, with the rows above it at full opacity and the rows below it not drawn, an animated ripple ring (a dashed light oval wider than the shoulders) round the body at the line, and no drop shadow; a moving swimmer's arms reach over the water in turn, and one who holds still treads water in place; a diving player SHALL show only a small ripple ring where they are. A solo swimmer looks the same, and teammates see the same ring.

#### Scenario: Swim and dive
- **GIVEN** a solo player swimming in deep water
- **WHEN** they swim, then dive
- **THEN** while swimming only their upper body is drawn, the ripple ring marks the line and no shadow is drawn; while diving only the dive ripple ring is drawn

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

### Requirement: Frame budget
No actor or structure animation SHALL have more than 6 unique frames per facing or play faster than 12 frames per second; a creature animation SHALL have at most 4 unique frames, and a character's drawn frames at most 48 unique 32×32 frames in all. The body gestures ("Body gestures") are made from those frames, not drawn, and are counted apart, each within the 6 frames and the 12 frames per second. Longer holds repeat frames instead of drawing new ones. Terrain, sea and foam overlays, such as the 8-frame shoreline, are not actor animations and are exempt.

#### Scenario: Too many frames
- **GIVEN** a creature animation with 5 unique frames
- **WHEN** the frame-budget check runs
- **THEN** it fails and names the creature and the animation

#### Scenario: Gestures inside the budget
- **GIVEN** the tracked gestures
- **WHEN** their frames and speeds are read
- **THEN** none has more than 6 frames in a facing or plays faster than 12 frames per second
