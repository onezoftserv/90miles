## MODIFIED Requirements

### Requirement: Interaction
The player SHALL interact with one interactable within reach (1.5 tiles, "The interact reach") via a single button: pick up, talk, use, climb, shoo. Among the enabled interactables within reach that the player may use, the one with the highest interact priority wins, and among equal priorities the nearest, but for a person to talk to: they SHALL be chosen before a fixed thing of the same priority (a palm, the bench, a post, a sign, a site) unless that thing is nearer by more than 10 px, so the thing still answers from its other side. A creature, a pick-up, a heavy find, a teammate and a way off the island give way to nobody. Things (pick-ups, palms, structures, signs) have the base priority; a creature that can be shooed has a higher one, so a perched gull is shooed before its palm is climbed. Dragging a downed player starts on press and lasts while the button is held. Timed interactions (pull a trap, cut a net) SHALL complete only while the player stays within reach and while the button is held for that interactable's hold time, 2 s unless the interactable sets another. Exactly 1 player, offline, chooses the same way.

#### Scenario: Drag a downed teammate
- GIVEN a downed teammate adjacent to the player
- WHEN the player holds interact
- THEN the teammate follows the player at 2 tiles/s until released

#### Scenario: Nearest interactable wins
- **GIVEN** a coconut 0.5 tiles away and a crate 0.9 tiles away
- **WHEN** the player presses interact
- **THEN** the coconut is used and the crate is not

#### Scenario: Releasing early cancels a timed interaction
- **GIVEN** a net that takes 2 s to cut
- **WHEN** the player holds interact for 1.5 s and releases
- **THEN** the net is not cut and holding again starts from 0 s

#### Scenario: A solo player shoos the gull perched over a palm
- **GIVEN** one offline player at the foot of a nest palm whose gull is perched there, both within reach
- **WHEN** the player presses interact
- **THEN** the gull flees and the palm's climb does not start

#### Scenario: With the gull gone, the palm is climbed
- **GIVEN** the same player after the gull has fled out of reach
- **WHEN** the player holds interact for the palm's hold time
- **THEN** the player climbs the palm and gets a coconut

#### Scenario: Solo, the person before the palm
- **GIVEN** one offline player between a person and a palm that stand a tile apart
- **WHEN** they press interact halfway between the two, and again at the palm's foot with the person behind it
- **THEN** the first talks to the person and the second climbs the palm

#### Scenario: Solo, a find at your feet
- **GIVEN** one offline player with a coconut lying nearer than the person beside it
- **WHEN** they press interact
- **THEN** the coconut is picked up

#### Scenario: Solo, a drum set down beside somebody
- **GIVEN** one offline player who let go of a heavy find that lies nearer than the person beside it
- **WHEN** they press interact
- **THEN** they lift it again
