## MODIFIED Requirements

### Requirement: A picked look
A player with a picked look SHALL be drawn on every peer with that body, skin and hair, in the seat's clothing colour; a player without one is drawn in the seat's look. The clothes SHALL have a cut of their own on each body, for the seats' looks as for a picked one, so that a dressed man and a dressed woman with the same hair are told apart from the front, the side and the back (20 px or more of a standing frame). From the neck to the hem the shirt SHALL be the same on both, so that a gesture, which draws it again, never changes its length. The host SHALL refuse a look off the lists (a companion's head, the olive cap, a skin row that doesn't exist) and draw the seat's look instead. Drawing only.

#### Scenario: Every peer draws the same look
- **GIVEN** a host and a client who picked looks in the lobby
- **WHEN** the run starts
- **THEN** both peers draw each player in their picked look

#### Scenario: A look off the lists
- **GIVEN** a join request whose look names a companion's head
- **WHEN** the host spawns the player
- **THEN** the player is drawn in the seat's look

#### Scenario: Solo, a woman
- **GIVEN** exactly one offline player who picked a woman's body
- **WHEN** the run starts
- **THEN** she wears the T-shirt and the skirt, the T-shirt in the first seat's blue

#### Scenario: She talks
- **GIVEN** a player who picked a woman's body
- **WHEN** she talks, works or carries something
- **THEN** her shirt ends at the skirt in every frame, as when she stands
