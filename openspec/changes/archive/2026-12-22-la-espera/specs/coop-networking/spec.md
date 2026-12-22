## MODIFIED Requirements

### Requirement: Rest on every peer
Resting SHALL be host state. A peer asks to lie down or to get up for its own player only (`RestKeeper.request_rest`, `request_wake`); a completed hold on a bed is the host's interaction, and the host lies that player down in the bed or tells them why not. The host decides and tells every peer in the run who rests and how (siesta, sleep, a bed or a wait for the dark), with how many of the party sleep and how many must, whenever that changes, and tells a joiner once its island has loaded. The host tells one peer alone why its player was refused or what woke it, and a player who slept a whole day in a bed reads its waking line. A client applies only what the host sends (lists that pair up, real states), sets each body's rest state from it so its own player lies still in its prediction, and never changes the host by changing its own copy. While some but not all of the party sleep, each sleeper's screen reads "X de N durmiendo"; a player in a bed counts as asleep, and one in a siesta or a wait reads "X de N descansando". Solo has no client: nothing is sent, and no count is shown for a party of one.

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

#### Scenario: A client sleeps a day in the bed
- **GIVEN** a host and a client on the storm key after the hurricane, both in the family's house
- **WHEN** the client holds interact on the bed, then the host's player does too
- **THEN** both are in the bed on both peers, the client read "1 de 2 durmiendo" until the host lay down, the pace is 6, and after a whole day both get up restored, each reading the waking line

#### Scenario: A joiner sees the bed
- **GIVEN** a host asleep in the family's bed
- **WHEN** a client joins and its island loads
- **THEN** the client's copy has the host's player in the bed and draws the mark over that body
