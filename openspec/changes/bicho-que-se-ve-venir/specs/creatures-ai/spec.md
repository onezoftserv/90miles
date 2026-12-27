# creatures-ai

## MODIFIED Requirements

### Requirement: Loot flies out of a kill
A killed creature's drops SHALL land a short way round its body, apart from each other, and every peer SHALL draw each drop flying there from the body. On each peer a drop SHALL be offered to that peer's own player (the prompt, its arrow, a press) from the frame in which that peer first draws it: one that a swing knocked loose is drawn, and so offered, when the stroke is seen to land. The host SHALL take a guest's press by the rules it had, for it cannot know what a guest has seen yet.

#### Scenario: A crab killed
- **WHEN** a crab with one raw crab as loot is killed
- **THEN** the raw crab lies 10 px from where the crab died and every peer draws it flying there in 0.35 s

#### Scenario: Taken at once
- **WHEN** a thrown item is still in flight
- **THEN** it can already be taken

#### Scenario: Solo
- **WHEN** one player offline kills a crab
- **THEN** its meat flies out and lands the same way

#### Scenario: Solo, no prompt before the blow
- **GIVEN** one offline player with a machete beside a crab with its last health
- **WHEN** they swing at it
- **THEN** no prompt names the meat while the crab is still seen standing, and it is named on the first frame the meat is seen

#### Scenario: A friend's kill
- **GIVEN** a client who stands beside a crab that the host kills
- **WHEN** the host's stroke is not yet seen to land on the client's screen
- **THEN** nothing is offered there, and from the frame the meat is seen it is
