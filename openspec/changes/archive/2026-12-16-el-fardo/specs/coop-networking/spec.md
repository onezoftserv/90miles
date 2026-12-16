## ADDED Requirements

### Requirement: The bale on every peer
The bale's beat SHALL travel to every peer in the crossing's plan, so every rider and a joiner see it float; a client's grab hold on it SHALL be completed on the host, which alone takes it, sets the run flag and names the taker in the crossing's play state, from which every peer shows the taken line and hides the piece. A joiner during the crossing gets the plan and the taken map, and no line for a take that came before it joined. The bale's owners show, call and leave on every peer through the smugglers' messages, and their arrival notice SHALL be sent by the host to every peer when their boat comes ashore; a joiner after it gets them ashore with no notice. Solo: nothing is sent.

#### Scenario: A client takes the bale
- **GIVEN** a host and a client aboard one raft with the bale passing within the client's reach
- **WHEN** the client holds interact on it
- **THEN** the host puts the bale in the client's bag and sets the run flag, and both peers show the taken line and no longer draw the piece

#### Scenario: Their arrival on every peer
- **GIVEN** a host and a client on an island where the bale's owners stand, at dusk
- **WHEN** night falls and their boat comes ashore
- **THEN** both peers show the arrival notice once
