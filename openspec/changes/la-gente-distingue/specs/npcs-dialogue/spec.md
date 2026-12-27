## ADDED Requirements

### Requirement: Whoever a friend brought along says who they are
A player whose first talk of the run with a companion comes when it already goes with the party SHALL be told, once a run and in one handwritten line of that companion's own (the state `presento`), who it is and what the deal with the party is. A player who met that companion in an earlier run ("NPC memory") knows both and SHALL NOT be told. Whatever cannot wait SHALL come first: a need, a cure or a hand-over, a favour paid, the guard ashore, a patrol boat about to show, a loss it has not told that player ("A need told once"), the hurricane while it blows; the introduction then waits for the next talk. It SHALL come before the small talk between companions, the news and its own small talk. It SHALL be said only while the party has two players or more, and what is still to be said SHALL come back with a saved run. A talk with a companion that goes with the party SHALL NOT be a first meeting for the libreta. Every companion SHALL have that line in Spanish and English, no longer than a call window holds, and SHALL ask in it for nothing that may be settled already. Exactly 1 player, offline, took every companion along and hears none of them.

#### Scenario: A friend's companion
- **GIVEN** a host whose player brought El Chino along, and a client whose player never talked with him
- **WHEN** the client's player talks to him while he is hungry, and again once he has eaten
- **THEN** the first talk is about his hunger, the second is his introduction, a third is small talk, and the client's libreta gets no page about him

#### Scenario: Somebody has died
- **GIVEN** the same two, a player who died on this island, and a client's player he has told neither that nor who he is
- **WHEN** the client's player talks to him, and again
- **THEN** the first talk is about who is missing and the second is his introduction; with the hurricane blowing, it waits until it has gone

#### Scenario: Friends for several runs
- **GIVEN** a host whose player brought El Chino along, and a client whose player met him in an earlier run
- **WHEN** the client's player talks to him
- **THEN** he does not introduce himself, and the talk is his news or small talk

#### Scenario: Who took him along
- **GIVEN** the same party
- **WHEN** the host's player talks to him
- **THEN** he does not introduce himself

#### Scenario: Solo
- **GIVEN** one offline player with El Chino in the party
- **WHEN** they talk to him three times
- **THEN** each time it is his small talk

### Requirement: An errand a friend did
When a player pays a favour, every other player who had heard its offer or its reminder, in the NPC's own words or in those it says under an inspector's eye ("Watched lines"), and is on the island SHALL read, once, who did it and whose errand it was ("Papo ya cumplió ese encargo: lo de Ramón." / "Papo already took care of that errand: the one for Ramón."), each in their own language. A player who was never asked, who is off the island, or who joins later SHALL read nothing, and neither SHALL whoever paid. Solo: the lone player hears the thanks, as ever.

#### Scenario: Both were asked, one brings it
- **GIVEN** a host and a client whose players both heard Ramón ask for wood
- **WHEN** the host's player brings it
- **THEN** the client reads who did it and whose it was, and the host reads nothing

#### Scenario: Asked under the inspector's eye
- **GIVEN** the same two on a reef where Garrido stands and nobody has bribed him, so that Ramón asked both in a low voice
- **WHEN** the host's player brings the wood
- **THEN** the client reads who did it and whose it was

#### Scenario: Solo, asked under the inspector's eye
- **GIVEN** exactly one offline player on a reef where Garrido stands and nobody has bribed him
- **WHEN** Ramón asks them for wood in a low voice
- **THEN** their libreta lists the errand, as it does without Garrido

#### Scenario: Only one was asked
- **GIVEN** the same two, and an errand only the host's player heard of
- **WHEN** the host's player does it
- **THEN** the client reads nothing

#### Scenario: Solo pays a favour
- **GIVEN** one offline player who was asked for Ramón's wood
- **WHEN** they bring it
- **THEN** they hear his thanks and no notice shows

### Requirement: Whoever comes after a friend settled
A player who first meets a person the party has already settled with SHALL NOT be asked for it again. The informer paid for the day (`greet_paid`) and the inspector bribed for the day (`greet_bribed`) SHALL greet them as somebody whose people have paid, and say until when it lasts; to a player who met them in an earlier run ("NPC memory") each SHALL say so in other words that do not present him, and so SHALL the inspector to a player of a party already fined in this run, or from which somebody ran ("The inspector knows whom he has stopped"). These greetings answer this run, so they come before those a known face hears. The boatman whose motor runs SHALL greet them with the parts and, while it is still to be had, the tow, before any greeting for a face he knows, and SHALL NOT speak of the motor as broken after it. Once his tow has left with others he SHALL say so to whoever talks to him, and ask for no parts nor speak of the rope. Nothing about what is owed, taken or paid changes. Solo: the lone player pays after being greeted, so hears the greetings as they were.

#### Scenario: The tribute was paid
- **GIVEN** a host whose player paid Eusebio today, and a client whose player has not met him
- **WHEN** the client's player talks to him
- **THEN** he says that their people have already brought it and that it lasts until sunup, and asks for nothing

#### Scenario: The tribute was paid, and he knows the face
- **GIVEN** the same, but the client's player met Eusebio in an earlier run
- **WHEN** the client's player talks to him
- **THEN** he does not say his name: he keeps their page up to date, their people have already brought it, and it lasts until sunup

#### Scenario: The motor runs
- **GIVEN** a host whose player brought Yoyo all his parts
- **WHEN** the client's player meets him
- **THEN** he says that the motor runs and to tie the raft to his stern, and asks for no parts

#### Scenario: The tow has left
- **GIVEN** a host whose player brought Yoyo all his parts and set off with his tow, and a client whose player stayed
- **WHEN** the client's player talks to him, for the first time or again
- **THEN** he says that the motor runs and that today's tow has left, and asks for nothing

#### Scenario: Fined, and paid for by a friend
- **GIVEN** a party that Garrido has fined, and a friend who then paid him in advance
- **WHEN** another player meets him
- **THEN** he does not present himself: a fine is in his book, the group has paid too, and it lasts until dawn

#### Scenario: Solo meets the informer
- **GIVEN** one offline player who has not met Eusebio
- **WHEN** they talk to him
- **THEN** he greets them and asks for his tribute

### Requirement: Who robbed them
When a camp of balseros or the broken raft's tubes are robbed, whoever did it SHALL read that they did ("Les robaste a los otros balseros. A nadie le cae bien."), and every other player on the island SHALL read who it was, each in their own language. A player who is off the island, and pays nothing for it, or who joins later reads nothing ("The other balseros on every peer"). Solo: the lone player reads that they did it.

#### Scenario: A client robs the camp
- **GIVEN** a host and a client, Papo, on an island with the camp
- **WHEN** Papo takes everything
- **THEN** he reads "Les robaste a los otros balseros…" and the host reads "Papo le robó a la gente del campamento…"

#### Scenario: Solo robs them
- **GIVEN** one offline player at the camp's pile
- **WHEN** they take everything
- **THEN** they read that they robbed the other balseros
