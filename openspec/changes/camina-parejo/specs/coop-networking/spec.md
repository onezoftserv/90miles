## ADDED Requirements

### Requirement: A friend walks at the pace of their own steps
The figure of a player who joined SHALL be drawn, on the host and on every other client, at the pace their steps were made in their own game: the number of the last intent the host has taken tells its time, and the drawing stays as far behind the newest as that friend's line needs to have four of five in time (from 0.02 s on the host and 0.075 s on a client, at most 0.25 s). On the host their body SHALL take each step when it comes, every rule SHALL read the body's place, and only the figure, what hangs over or under it (name, bubble, marks, floats, swing, a creature on the head), the sound of its steps, the light in its hand, the load it drags and the camera of whoever watches it are drawn off it, together and never over 3 tiles. A friend who is down, led, dropped or whose steps have not come for 0.4 s SHALL be drawn where the host has them, on every peer, and so SHALL one whose line was cut that long until the host has run through the steps of the cut; the figure SHALL NOT turn round nor walk as it goes there, nor as it comes back to where they stopped. The same goes for a soldier on a client's screen, who while he stands SHALL be drawn looking where the host has him looking, and for an animal's legs. One's own player, and so the solo player, SHALL be drawn in its place.

#### Scenario: Steps that come in clumps
- **GIVEN** a host and a friend walking east whose steps stop coming for 0.1 s and then come seven at once, over and over
- **WHEN** the host's screen is drawn for five seconds
- **THEN** the body stands still and leaps, and the figure goes on in every frame at between half and one and a half times a walk's pace

#### Scenario: Another client sees the same friend
- **GIVEN** the same friend and a second client
- **WHEN** the host's states of the friend come to it every 0.05 s
- **THEN** the friend is drawn walking as evenly there

#### Scenario: The friend's line is cut
- **GIVEN** a friend who walks when their line is cut
- **WHEN** 0.4 s have passed with no step
- **THEN** on the host and on every other client their figure settles where their body stands, still facing the way it went, and goes wherever the host puts the body meanwhile

#### Scenario: Back from a long cut
- **GIVEN** a friend whose line comes back after half a second, one, two or five, with up to 2.5 s of steps not told yet
- **WHEN** the host runs through them, eight a frame
- **THEN** on the host and on the other clients the figure runs with the body, never leaps ahead or goes back, and from then on walks at the friend's own pace

#### Scenario: A lamp at night
- **GIVEN** a friend with a lit torch whose steps come in clumps to the host
- **WHEN** the host's screen is drawn
- **THEN** the flame stays in the figure's hand and its pool of light around it, and what sees or fears the light reads the body's place

#### Scenario: Solo
- **GIVEN** one offline player who walks
- **WHEN** each frame is drawn
- **THEN** the figure is in the body's place

#### Scenario: A friend stops on an uneven line
- **GIVEN** a friend who walks east, on whose line nothing comes for 3 frames as they stop
- **WHEN** the steps come, and the figure had gone on past where they stand
- **THEN** it comes back to their place still facing east, and its legs stand still

#### Scenario: A soldier stops on an uneven line
- **GIVEN** a client on whose line nothing comes for 0.3 s as a soldier who walks east stops to look round
- **WHEN** his drawing, which had gone on past the place, comes back to it
- **THEN** he is drawn standing and looking east all the while

#### Scenario: A friend drags a drum
- **GIVEN** a friend who drags a drum alone, whose steps come to the host in clumps
- **WHEN** the host's screen is drawn
- **THEN** the drum stays as far behind their figure as it is behind them for the rules, and lies in its place once they let go
