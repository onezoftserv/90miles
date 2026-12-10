# Spec Delta

## ADDED Requirements

### Requirement: Off-screen teammate pointers
While a living teammate on the local player's island has their centre outside the view, the local player's HUD SHALL draw one small arrow pointing at them, where the line from the view's centre to them crosses the frame (8,96) to (632,300), in one of eight directions, tinted so it is told apart from the raft-site arrow. A downed teammate's arrow SHALL be in the alert colour, blink (steady with reduce flashes on) and carry their name beside it. Each peer draws its own pointers from the positions and states it already has; nothing is sent and the simulation never changes. Solo there is no teammate and no companion with a body in the world, so nothing is shown; the rule for a companion who falls behind is added when companions exist.

#### Scenario: Solo shows nothing
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player walks until the raft site is out of view
- **THEN** no teammate pointer is drawn and the raft-site arrow shows as before

#### Scenario: A teammate walks off
- **GIVEN** a host and a client standing together
- **WHEN** the client's player is moved far to the east of the host's view
- **THEN** the host's HUD shows one arrow on the frame pointing east at them, with no name, and none for the host's own player

#### Scenario: A downed teammate
- **GIVEN** a teammate out of view
- **WHEN** they go down
- **THEN** their arrow is marked downed and their name is drawn beside it, inside the frame and off the arrow

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host's player is far to the west of the client's view and goes down
- **THEN** the client's HUD shows an arrow pointing west with the host's name

### Requirement: Teammate pointers keep clear and hide
A teammate pointer and a downed teammate's name SHALL never cover a HUD window, the raft-site arrow, another pointer or another name: a pointer whose place is taken moves along its edge of the frame to the nearest clear place within the tuning's steps, downed teammates first, and is not drawn where there is none; a name with no clear place is left out. No pointer is drawn for a teammate who is in view, dead, on a crossing or not drawn in the world, and none at all while the local player is at sea or the crafting list, a sign note or a full screen is up. Solo, nothing is drawn in any of these cases.

#### Scenario: The raft site and a teammate in the same direction
- **GIVEN** a host whose teammate and raft site are both out of view at the same point
- **WHEN** the HUD refreshes
- **THEN** both arrows show and their rects do not touch, and neither touches a HUD window

#### Scenario: Under a list or a screen
- **GIVEN** a pointer on show
- **WHEN** the crafting list opens, or a full screen shows
- **THEN** no pointer is drawn, and it returns when that closes

#### Scenario: A dead teammate
- **GIVEN** a downed teammate out of view with a pointer
- **WHEN** they die
- **THEN** their pointer goes
