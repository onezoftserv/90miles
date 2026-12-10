# Spec Delta

## ADDED Requirements

### Requirement: Rest on every peer
Resting SHALL be host state. A peer asks to lie down or to get up for its own player only (`RestKeeper.request_rest`, `request_wake`); the host decides and tells every peer in the run who rests and how (siesta or sleep), with how many of the party sleep and how many must, whenever that changes, and tells a joiner once its island has loaded. The host tells one peer alone why its player was refused or what woke it. A client applies only what the host sends (lists that pair up, real states), sets each body's rest state from it so its own player lies still in its prediction, and never changes the host by changing its own copy. While some but not all of the party sleep, each sleeper's screen reads "X de N durmiendo". Solo has no client: nothing is sent, and no count is shown for a party of one.

#### Scenario: A client lies down
- **GIVEN** a host and a client at night by a lit fire
- **WHEN** the client presses rest
- **THEN** the host has the client's player asleep, the client's own body lies still, both peers draw the mark over that body and the client reads "1 de 2 durmiendo"

#### Scenario: A threat wakes both
- **GIVEN** both players asleep and the pace at 6
- **WHEN** a raid is warned
- **THEN** both are awake on both peers, the pace is 1 and the client reads what woke it

#### Scenario: A client's own copy changes nothing
- **GIVEN** a host and a client, both awake
- **WHEN** the client marks both players asleep in its own keeper
- **THEN** the host has nobody asleep and the pace is 1

#### Scenario: Solo sends nothing
- **GIVEN** one offline player
- **WHEN** they sleep and wake
- **THEN** the rules run on their own peer with no message and no count
