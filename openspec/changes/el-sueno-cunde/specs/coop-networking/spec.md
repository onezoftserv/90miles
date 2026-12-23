## MODIFIED Requirements

### Requirement: Rest on every peer
Resting SHALL be host state. A peer asks to lie down or to get up for its own player only (`RestKeeper.request_rest`, `request_wake`); a completed hold on a bed is the host's interaction, and the host lies that player down in the bed or tells them why not. The host decides and tells every peer in the run who rests and how (siesta, sleep, a bed or a wait for the dark), with how many of the party sleep and how many must, whenever that changes, and tells a joiner once its island has loaded. The host tells one peer alone why its player was refused or what woke it, and a player who slept a whole day in a bed reads its waking line. A client applies only what the host sends (lists that pair up, real states), sets each body's rest state from it so its own player lies still in its prediction, and never changes the host by changing its own copy. While some but not all of the party sleep, each sleeper's screen reads "X de N durmiendo"; a player in a bed counts as asleep, and one in a siesta or a wait reads "X de N descansando". While the party sleeps and the host's world runs faster, the host SHALL still count in real seconds what waits on a person or a line: how long since a client was last heard, how long someone at the door has to come in, how long a dropped or away player has to come back, how long a speech bubble stays up, and the steps of a dead friend's crab. While a friend is out on a crossing, whoever lies down reads "Hay gente en la mar: el tiempo va a su paso" in place of the count, and whoever is up is not called to lie down. Solo has no client: nothing is sent, and no count is shown for a party of one.

#### Scenario: A client lies down
- **GIVEN** a host and a client at night by a lit fire
- **WHEN** the client presses rest
- **THEN** the host has the client's player asleep, the client's own body lies still, both peers draw the mark over that body and the client reads "1 de 2 durmiendo"

#### Scenario: A threat wakes both
- **GIVEN** both players asleep and the pace at 20
- **WHEN** a raid is warned
- **THEN** both are awake on both peers, the pace is 1 and the client reads what woke it

#### Scenario: A client's own copy changes nothing
- **GIVEN** a host and a client, both awake
- **WHEN** the client marks both players asleep in its own keeper
- **THEN** the host has nobody asleep and the pace is 1

#### Scenario: A good line is not taken for a silent one
- **GIVEN** a host and a client asleep, the pace 20
- **WHEN** a quarter of a real second passes between two of the client's signs of life
- **THEN** the host does not show the client's player as silent

#### Scenario: Dropped while the others sleep
- **GIVEN** a dead player's line drops while the living sleep and the pace is 20
- **WHEN** one real second passes
- **THEN** one second of their time to come back is gone

#### Scenario: A client's own bar
- **GIVEN** a host and a client asleep by a fire
- **WHEN** the host gives the client's player energy
- **THEN** the bar over the client's closed eyes rises with it

#### Scenario: Solo sends nothing
- **GIVEN** one offline player
- **WHEN** they sleep and wake
- **THEN** the rules run on their own peer with no message and no count

#### Scenario: A client sleeps a day in the bed
- **GIVEN** a host and a client on the storm key after the hurricane, both in the family's house
- **WHEN** the client holds interact on the bed, then the host's player does too
- **THEN** both are in the bed on both peers, the client read "1 de 2 durmiendo" until the host lay down, the pace is 20, and after a whole day both get up restored, each reading the waking line

#### Scenario: A joiner sees the bed
- **GIVEN** a host asleep in the family's bed
- **WHEN** a client joins and its island loads
- **THEN** the client's copy has the host's player in the bed and draws the mark over that body

### Requirement: What a player did before a drop is still theirs
When a player rejoins under a new peer id, the host SHALL hold as theirs what it had written down for them: the seconds slept this night and in a bed this stay, the found texts read this run, the first hearing of a radio, the time an inspector leaves them alone, the rocks and debris that have already cut them in this crossing, and, on every peer, their place in the crossings that ended before the party moves on. Nothing paid once SHALL be paid again for having dropped, and nothing earned SHALL be lost. A game of dominoes ends with the drop. Solo is unchanged: the lone player never drops.

#### Scenario: Slept before the drop
- **GIVEN** Papo has slept a full night's seconds by a fire, before dawn
- **WHEN** his connection drops, he rejoins, and dawn comes
- **THEN** he keeps the energy he slept back, and if he is asleep he reads that he slept the night through

#### Scenario: Read before the drop
- **GIVEN** Papo has read the diary and gained its Ánimo
- **WHEN** his connection drops, he rejoins and reads it again
- **THEN** its page opens and he gains no Ánimo

#### Scenario: Ashore before the others
- **GIVEN** Papo's crossing has ended and he waits for a rider still at sea
- **WHEN** his connection drops and he rejoins
- **THEN** every peer reads his crossing's result under his new peer id

#### Scenario: Solo
- **GIVEN** one offline player who sleeps in two stretches of one night and reads the diary twice
- **WHEN** dawn comes
- **THEN** both stretches count toward the night and the diary paid once
