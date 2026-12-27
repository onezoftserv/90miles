## ADDED Requirements

### Requirement: Nobody ashore tells the wrong hour
A line that somebody who stands on an island says to a player SHALL NOT name an hour, a sun or a rain that may not be there, unless its entry or the line itself has a condition on the hour or the weather. A line that only tells of a greeting is not one. El Loco SHALL open his first talk with a line of the squall while one blows and with one of the night by night, for a stranger, and with his usual one otherwise; for somebody he knows, his second line in a squall is about the leaks and not about the shade. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two in the morning
- **GIVEN** one offline player who meets Eusebio, Garrido or la señora del cayo by night
- **WHEN** they greet the player
- **THEN** nobody says good morning or good day

#### Scenario: Solo, a squall at El Loco's
- **GIVEN** one offline player who has never met El Loco, in a squall
- **WHEN** they talk
- **THEN** what he takes for the forecast is thunder, and he offers a roof and not shade

### Requirement: Friends are hailed as friends
Once the favour of a balseros group is done in the run, by anybody of the party, the group SHALL hail the players it sees first on another island with a call of its own (`call_friends`, three ways), in place of the call for strangers; a group that was robbed still calls thieves, and with the sea shut by a hurricane they still call the storm. A player who talks to a group before it hailed anybody on that island SHALL count as hailed. Being given the rope SHALL have three ways to be thanked. Solo: the lone player's favour is the party's.

#### Scenario: Solo, the rope people again
- **GIVEN** one offline player who gave the rafters their rope
- **WHEN** they see the player on the next island
- **THEN** they hail them as the one with the rope and not as a stranger

#### Scenario: Solo, talked to first
- **GIVEN** one offline player who talks to the rafters before they saw them
- **WHEN** the group sees the player afterwards on that island
- **THEN** no hail follows

### Requirement: The smugglers tell the deal once
On the deal, the smugglers SHALL tell a player the whole of it (what they have, the price, the photo, how to accept) the first time in a run, and in two lines from then on, on whatever island; to whoever heard it in an earlier run, whichever of the two forms they heard longest ago. When the guard brought the party back to the island where they stand and the player had heard the deal before in that run, they SHALL say that they know it, and how to accept. Every form of the deal is the offer: the next talk pays. In a robbery, whoever talks to them SHALL hear one of three lines, which take turns over the run. The host remembers whom they told, also in a run left for later. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second night
- **GIVEN** one offline player who heard the whole deal on one island and did not pay
- **WHEN** they talk to the smugglers on another one
- **THEN** they hear it in two lines, and their next talk pays

#### Scenario: Solo, back from the guard
- **GIVEN** one offline player who heard the deal, was caught and stands on the same island again
- **WHEN** they talk to the smugglers
- **THEN** they are asked whether they got caught, and the price is the same

#### Scenario: Solo, robbed twice
- **GIVEN** one offline player who is robbed on two islands of a run and talks to them both times
- **WHEN** they answer the second time
- **THEN** it is not the line of the first time

### Requirement: Ramón remembers where you met
A talk with a skipper by his own boat SHALL set the run flag `<his id>_junto_al_bote`. Ramón, greeting somewhere else a party that talked to him by his boat in that run, SHALL open with the three nails he had lost, and SHALL NOT give his name again; the photo of his son and the trip in his boat still go first. By his boat he SHALL NOT give his name to a player who met him in an earlier run, nor to one who met him elsewhere in this one (`<route>_greet_met`). With no guard post on that coast, his talk about the nails SHALL send the player to the three houses on the point. The trap mended by somebody who knew him from an earlier run SHALL have lines of its own, true too for whoever knows him and never mended it: they do not say that the player knows the knot or the salt already, and what the salt does is in them. The six people with a greeting for an old acquaintance (Ramón, Fefa, Tito, Caridad, Mirta, El Loco) SHALL use it from the fourth run in which a player meets them. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, from the cove to the reef
- **GIVEN** one offline player who talked to Ramón by his boat and left on their own raft
- **WHEN** they meet him by his traps on the next island
- **THEN** he says that the nails turned up, and does not introduce himself

#### Scenario: Solo, a face from another run at the cove
- **GIVEN** one offline player who met Ramón in an earlier run
- **WHEN** they talk to him first by his boat
- **THEN** he does not introduce himself

#### Scenario: Solo, the fourth meeting
- **GIVEN** one offline player who met Ramón in three earlier runs
- **WHEN** he greets them
- **THEN** it is the greeting for an old acquaintance

### Requirement: What goes on now comes first
Among the news Ramón has to tell as a companion, a loss (a death, a companion lost or left behind, a raft broken, being taken back) SHALL come first, then what goes on now (the hurricane that blows, the sky before one, the squall, the fog, the heat), and then everything that is over. While a hurricane blows he SHALL have a line about it. About a capture he was in himself he SHALL speak as one who was in it, and only somebody who was elsewhere asks how it was. His chat about the last stretch SHALL NOT be said before the last island. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, in a hurricane after a capture
- **GIVEN** one offline player with Ramón, caught on the island before, while a hurricane blows
- **WHEN** Ramón brings up some news
- **THEN** it is the hurricane

#### Scenario: Solo, caught together
- **GIVEN** one offline player and Ramón, released after a capture
- **WHEN** he speaks of it
- **THEN** he speaks of the form he got himself

#### Scenario: Solo, on the third island
- **GIVEN** one offline player with Ramón on the third island
- **WHEN** he has said all his chats
- **THEN** none of them was about the last stretch

## MODIFIED Requirements

### Requirement: One favour
A standing NPC's first quest SHALL be its one favour, kept in the libreta of each player who was asked ("What people asked, in the libreta") and in no other quest log. While it is open, a player who has already met the NPC and for whom every step's conditions hold SHALL see the favour's prompt line ("[E] Darle la madera a Ramón"); their completed hold SHALL make the host apply every step's `on_complete` effects to that player, pay the quest's rewards to that player (an item that does not fit their inventory is laid at the NPC's feet, or by the nearest of its people, for a camp), mark the favour done for the whole party, set the run flag `<quest id>_done`, tell every peer, and play `<quest>_done` to that player. A first talk SHALL never take anything. A player for whom the conditions do not hold gets the `<quest>_active` closing line and nothing is taken or paid. Once done, the favour SHALL never be taken or paid again in that run, by any player. Ramón's favour (`ramon_la_nasa`) SHALL ask for 2 driftwood held by the talking player and pay 1 lobster and 2 rope; his first refusal line SHALL be "Sin los dos palos no arreglo ni una jaula de grillos." Solo: one player does the whole favour alone, and the reef's own beach holds the driftwood. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the favour
- GIVEN a 1-player offline run on island 3 whose player has met Ramón and holds 3 driftwood
- WHEN the player completes the hold
- THEN the prompt had read "[E] Darle la madera a Ramón", the player holds 1 driftwood, 1 lobster and 2 more rope, the favour is done and the flag `ramon_la_nasa_done` is set

#### Scenario: Solo, refused
- GIVEN a 1-player offline run whose player has met Ramón and holds 1 driftwood
- WHEN the player talks
- THEN the closing line is "Sin los dos palos no arreglo ni una jaula de grillos." and the inventory is unchanged

#### Scenario: Solo, once
- GIVEN the favour done in a 1-player offline run
- WHEN the player brings 2 more driftwood and talks
- THEN nothing is taken or paid and the closing line comes from `ramon_la_nasa_after`

#### Scenario: Solo, he asks first
- GIVEN a 1-player offline run whose player holds 3 driftwood and has not met Ramón
- WHEN the player talks
- THEN the intro plays and the player still holds 3 driftwood

#### Scenario: Shared in co-op
- GIVEN a host and a client on island 3 (with 1 player the favour is that player's)
- WHEN the client's player does the favour and then the host's player, holding 2 driftwood, meets Ramón and talks again
- THEN the host took the client's wood and paid the client, both peers know the favour is done, the host's player hears `ramon_la_nasa_met_after` and keeps the wood

### Requirement: The other raft
On islands 2 to 5, never the last, at most once a run and on 20% of them by the set piece `other_raft`'s own dice, three balseros SHALL stand by the first palm beside their broken raft and two spare inner tubes. They SHALL NOT trade. While a visible player is within 7 tiles and their motor is dead, they SHALL argue, each line said by the next of them and heard by every peer who is not in a talk: an answer as soon as its question can have been read, the next question 7 s after that, and a rest of 50 s once a round of it is over. The argument SHALL NOT begin before their hail has been on the screen for as long as it takes to read. While a squad of the guard is out on the island (rowing in, ashore or rowing back) they SHALL NOT argue: with a visible player near they say one line as they learn of it (`call_squad`) and one once the squad is gone (`call_squad_gone`), each at most once a landing, in three ways; with nobody near they say nothing.

#### Scenario: A lone player walks up to the argument
- **GIVEN** one offline player landing where the set piece stands
- **WHEN** they come within 7 tiles
- **THEN** the three call out their lines in turn

#### Scenario: A lone player hears the hail first
- **GIVEN** one offline player who comes within their sight for the first time
- **WHEN** they call out to them
- **THEN** no line of the argument is said until the hail has been read

#### Scenario: Solo, the guard lands
- **GIVEN** one offline player beside them while they argue
- **WHEN** a squad rows in, walks the island and goes back aboard
- **THEN** they say one line as it lands, nothing while it is ashore, one line once it is gone, and then the argument goes on
