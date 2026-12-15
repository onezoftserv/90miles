## ADDED Requirements

### Requirement: The set-piece panel
A press at a set piece's site (it has a thing's priority: within reach the nearest thing is offered, so a player on the site's cell gets the site and one on a pick-up or sign beside it gets that) SHALL open the set-piece panel on that player's HUD: the piece's name, its words, then one row per choice, each saying what it does in at most two rows, a row whose needs do not hold for that player now dimmed. The prompt names what a player would look at with the HUD's own words for the piece when it has them (the living-room raft: "adentro de la casa"), else the piece's name. Up and down move the highlight; interact asks the host for the highlighted choice and closes the panel; a dimmed row asked shows its refusal line and asks nothing; pause closes it and picks nothing. It also closes when the player is more than 3 tiles from the site, goes down or leaves, when a screen takes the HUD, or when the piece closes. Nothing in it changes the game. One player offline: the same, the ask a local call.

#### Scenario: Solo opens the living-room raft
- **GIVEN** one offline player who is no Mecánico, at the house's door with the piece open
- **WHEN** they press interact
- **THEN** the panel shows "La balsa en la sala", its words and three rows, the window's dimmed

#### Scenario: A dimmed row
- **GIVEN** that panel open
- **WHEN** the player highlights the window's row and presses interact
- **THEN** its refusal line shows, the panel stays open and nothing was asked

#### Scenario: Pause picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and the piece is still open

#### Scenario: Walking away
- **GIVEN** that panel open
- **WHEN** the player walks 4 tiles from the door
- **THEN** the panel closes
