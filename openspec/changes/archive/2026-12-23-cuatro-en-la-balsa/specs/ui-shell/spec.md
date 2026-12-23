## ADDED Requirements

### Requirement: The lobby's raft
The lobby SHALL show a raft at sea with everybody aboard standing on it, the host first and then in join order, each over their own name, in the clothes of the look slot they will have in the run and in the look they picked in "Tu pinta". A free seat SHALL be an empty place on the deck over "Libre". While the host's session opens the raft is empty. The whole lobby SHALL fit the picture with four players aboard and its longest lines, in Spanish and in English.

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined, who picked a look in "Tu pinta"
- **WHEN** the lobby shows
- **THEN** they stand alone at the raft's first place in that look, over their name, and the other three places are empty over "Libre"

#### Scenario: Four aboard
- **GIVEN** a host and three friends
- **WHEN** the lobby shows on any of the four computers
- **THEN** the four stand on the raft, each over their own name and in clothes of a different colour

#### Scenario: Picking a look in the lobby
- **WHEN** a player steps the hair in "Tu pinta" and closes it
- **THEN** their figure on the raft has it, on their own screen and on everybody else's
