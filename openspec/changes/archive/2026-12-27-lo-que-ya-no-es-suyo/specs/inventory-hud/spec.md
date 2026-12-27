## ADDED Requirements

### Requirement: What stopped being theirs is not done
When a hold reaches its time, the host SHALL do what it was for only if that player can still use the thing then. If not, the press SHALL end with nothing done and nothing spent, and the next one starts from zero. A thing that stopped being theirs and is theirs again before the time is up is done as if nothing had happened. It holds for every hold, ashore and aboard. Solo: the one offline player's holds follow the same rule.

#### Scenario: Solo, a thief comes while the fire is being made
- **GIVEN** exactly 1 player, offline, at night on rock, a net in hand and wood and tinder in the bag, holding interact to make a *fogatica*
- **WHEN** a thieving crab comes within the net's reach, so that the press is now the net's, and they hold on to the end
- **THEN** no fire is made, and the wood, the tinder and the energy are still theirs

#### Scenario: A friend brings the last piece
- **GIVEN** two players on the beach, a mend open on the raft that lacks one rope, and one of them holding interact to launch
- **WHEN** the other puts the rope in before the second is up
- **THEN** the raft does not sail

#### Scenario: Theirs again in time
- **GIVEN** exactly 1 player, offline, halfway through a hold on a thing that they cannot use for a moment
- **WHEN** they can use it again before its time is up
- **THEN** it is done
