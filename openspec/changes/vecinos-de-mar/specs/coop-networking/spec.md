## ADDED Requirements

### Requirement: The neighbour on every peer
The neighbour's beat SHALL travel in the crossing's plan. The host alone SHALL decide an answer, from a rider's hold as every crossing point is decided, and SHALL send which answer it was, who gave it and when with the crossing's play state: on change, with each resync, and to a joiner at the host's next step, as the bottle's and the bale's outcomes go. Who the neighbour is, how they look and what lies on the empty raft SHALL not be sent: every peer reads them from the run's number. An answer already given SHALL come to a joiner or a returning rider as old news: they see the figure where it is and read no line again after its time. Run marks travel as every run flag does. A peer whose game does not know a neighbour's file SHALL refuse nothing: the game's version check already keeps such peers apart. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client answers
- **GIVEN** a host and a client on one raft with the man in the inner tube alongside
- **WHEN** the client holds the second point for 1 s
- **THEN** both see the points go, both read his answer, both gain the Ánimo, and the host's point does nothing any more

#### Scenario: Two hold at once
- **GIVEN** a host and a client who each hold a different answer
- **WHEN** the host's hold ends first
- **THEN** only the host's answer counts, and the client's hold ends with nothing taken

#### Scenario: A rider comes back
- **GIVEN** a client who dropped before the ice was bought and came back after the seller had answered
- **WHEN** their crossing is set up again
- **THEN** no point of his is offered and his answer does not show again

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player
- **WHEN** they answer a neighbour
- **THEN** everything applies and nothing was sent to anyone
