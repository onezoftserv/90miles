## MODIFIED Requirements

### Requirement: Rest on every peer
Resting SHALL be host state. A peer asks to lie down or to get up for its own player only (`RestKeeper.request_rest`, `request_wake`); a completed hold on a bed is the host's interaction, and the host lies that player down in the bed or tells them why not. The host decides and tells every peer in the run who rests and how (siesta, sleep, a bed or a wait for the dark), with how many of the party sleep and how many must, whenever that changes, and tells a joiner once its island has loaded. The host tells one peer alone why its player was refused or what woke it, and a player who slept a whole day in a bed reads its waking line. A client applies only what the host sends (lists that pair up, real states), sets each body's rest state from it so its own player lies still in its prediction, and never changes the host by changing its own copy. While some but not all of the party sleep, each sleeper's screen reads "X de N durmiendo"; a player in a bed counts as asleep, and one in a siesta or a wait reads "X de N descansando". While the party sleeps and the host's world runs faster, the host SHALL still count in real seconds what waits on a person or a line: how long since a client was last heard, how long someone at the door has to come in, how long a dropped or away player has to come back, how long a speech bubble stays up, and the steps of a dead friend's crab. While a friend is out on a crossing, whoever lies down reads in place of the count that the time goes at its own pace, with the friend's name when it is one ("Papo 'tá en la mar: el tiempo va a su paso") and "Hay gente en la mar: el tiempo va a su paso" when there are more, and whoever is up is not called to lie down. Solo has no client: nothing is sent, and no count is shown for a party of one.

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

### Requirement: Staying is everyone's word
The host SHALL decide a stay. A player's hold on the chair gives their word, and the run ends only once every living player of the run has given it and still keeps it, so no player is ever kept there by the others. The host SHALL take a word back from a player who walks more than 5 tiles away, goes down, is caught, leaves, drops or dies. A downed or dropped living player holds the stay until they are up again or gone. Every peer SHALL hear each word given or taken back (who wants to stay, and how many have still to sit; the one player whose word is the last missing reads that it is theirs; who is not staying after all, that player included, in words that hold whatever took the word back, unless it was their death), and the end, from the host alone. A player who was away when the others stayed SHALL get the same ending when they come back. Solo: the one player's word is everyone's, and nothing is sent.

#### Scenario: One word of two
- **GIVEN** a host and a client on the storm key with the chair open
- **WHEN** the client's player sits
- **THEN** the run goes on, the client reads that one has still to sit, and the host reads who wants to stay and that only their own word is missing

#### Scenario: Walking away
- **GIVEN** the client's player has given their word
- **WHEN** they walk more than 5 tiles from the chair before the host's player sits
- **THEN** the word is taken back on both peers, the client reads "Ya no te quedas a vivir aquí. El viaje sigue." and the host "Papo ya no se queda a vivir aquí. El viaje sigue.", and the host's player sitting ends nothing

#### Scenario: Both sit
- **GIVEN** both players by the chair
- **WHEN** both have held it to the end
- **THEN** the run ends on both peers with *Los que se quedan*

#### Scenario: Dead and away
- **GIVEN** the client's player is dead and their game has lost the connection
- **WHEN** the host's player sits, and the client connects again
- **THEN** the run ends on the client too, with *Los que se quedan*

### Requirement: A silent teammate is said
When the host has heard nothing from a client for 2 seconds and has not given it up as disconnected, every peer SHALL hold that player as silent, and every other player's notice row SHALL say once that their signal is gone, and once that it is back when they are heard again. One given up as disconnected gets no line then, whether they were silent first or not: their row says so. When they take their body back the others SHALL read that their signal is back, and when the wait for them ends without them, that it is over ("Se acabó la espera: Papo no volvió."), unless they died meanwhile, which is told as a death. One whose phone took them out of the game has lines of their own. Solo has no client, so nobody is ever silent.

#### Scenario: A friend's line stops and comes back
- **GIVEN** Yuni hosting, Dayana and Papo in a run
- **WHEN** nothing arrives from Papo's game for more than 2 seconds, and then it does
- **THEN** Yuni and Dayana read "Se fue la señal de Papo." within a few seconds, and then "Volvió la señal de Papo."

#### Scenario: Given up
- **GIVEN** Papo held as silent
- **WHEN** his connection is given up
- **THEN** he is held as disconnected, not silent, and no row says that he is back

#### Scenario: Back before the drop was noticed
- **GIVEN** Papo's game crashed and he is held as silent
- **WHEN** he joins again before his old connection is given up
- **THEN** the others read once that his signal is back

#### Scenario: Back after the drop
- **GIVEN** Papo given up as disconnected, his body waiting
- **WHEN** he joins again before his time runs out
- **THEN** the others read once "Volvió la señal de Papo.", and nobody reads that a newcomer came

#### Scenario: The wait ends
- **GIVEN** Yuni hosting, Dayana, and Papo given up as disconnected
- **WHEN** his time runs out
- **THEN** Yuni and Dayana read "Se acabó la espera: Papo no volvió.", and neither read of a wait before

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play
- **THEN** they are never silent and the line never shows

### Requirement: A newcomer is announced and brings their share
When a new player joins a run under way, every other player SHALL read one line with their name, by how they came (on the island, aboard, ahead), and the newcomer one line on where they are, with the friend's name when exactly one other living player is in the run and the newcomer did not turn up aboard ("Llegaste. Papo anda por esta isla.", "Papo va por el mar. Te toca esperar en la otra orilla."). From the second island the party has reached they SHALL also carry the units a raft asks for one more player (2 driftwood, 1 rope) and read so; once in a run for each player id, and never a player whose part of a saved run is given back. Solo: no line and nothing given.

#### Scenario: On the third island
- **GIVEN** a party of two on the third island of a run
- **WHEN** a friend joins for the first time
- **THEN** both read who came, and the friend has 2 driftwood and 1 rope and reads it

#### Scenario: One friend to find
- **GIVEN** a host playing alone, on an island or out at sea on a raft with no room
- **WHEN** a friend joins
- **THEN** the friend reads the host's name, and that the host is somewhere on this island or out at sea

#### Scenario: In and out
- **GIVEN** a friend who brought their share, left and was removed
- **WHEN** they join again
- **THEN** they bring nothing

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** their run begins
- **THEN** no line is read and nothing is given
