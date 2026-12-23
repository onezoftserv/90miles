## ADDED Requirements

### Requirement: Each friend keeps their place
In the lobby the host SHALL have look slot 0, or the one it had in the run that ended or in the kept one. Whoever comes in, to the lobby or to a run, SHALL get the slot they had the last time they were with this host, unless somebody aboard has it or somebody had it who has been here since the lobby opened or who belongs to the kept run; otherwise the lowest that nobody aboard has and that nobody who is away had, first of those of this party and then of other evenings; failing that, the lowest nobody aboard has. They SHALL keep it while they stay, whoever else leaves, and it SHALL be theirs again when they come back. The host tells them by the number of their game (`PlayerIdentity`), never by their name. The host's settings SHALL keep the slots of the twelve friends who played last with it, each from the moment they are in a run and however the game is then closed, so that each has the same colour another evening, in any order they come in; whoever was only in the lobby is not kept. A kept run deals the slots its own players had, and nobody else's before theirs. Nothing of this is sent. With exactly 1 player, offline, the slot is 0 and nothing is written.

#### Scenario: One goes out for a moment
- **GIVEN** a host with Papo, Yeny and Dayana in the lobby, in slots 1, 2 and 3
- **WHEN** Papo leaves
- **THEN** Yeny and Dayana keep slots 2 and 3, and Papo has slot 1 when he comes back

#### Scenario: Somebody new meanwhile
- **GIVEN** the same lobby with Papo and Yeny only, after Papo left
- **WHEN** a friend who never played here joins, and then Papo comes back
- **THEN** the new friend has slot 3 and Papo has slot 1

#### Scenario: Another evening
- **GIVEN** a host who closed the game after a trip with Papo in slot 1 and Yeny in slot 2
- **WHEN** they host again and Yeny comes in before Papo
- **THEN** Yeny has slot 2 and Papo slot 1

#### Scenario: Somebody who came in late
- **GIVEN** a run that Yeny joined after it began, in slot 2
- **WHEN** the host closes the window of the game
- **THEN** another evening Yeny has slot 2

#### Scenario: A friend who was not in the trip
- **GIVEN** a kept run of the host and Papo, in slots 0 and 1, and Yeny, who had slot 3 another evening
- **WHEN** the host goes on with it and Yeny comes in before Papo
- **THEN** Yeny has slot 3 and Papo slot 1

#### Scenario: Exactly 1 player
- **GIVEN** exactly 1 player, offline or hosting with nobody joined
- **WHEN** they play a run
- **THEN** they have slot 0 and the settings gain no friend

### Requirement: Nobody is dealt a friend's hair
When a player who picked no look would have the hair somebody else aboard has, the host SHALL deal them their slot's usual look with another hair: the first that nobody aboard has, among those that body usually has and then among the rest that need no winning. Their body, skin, clothes and what they fly stay. A look somebody picked SHALL never be changed, also when two pick the same. The run spawns each player in the look the lobby showed, and whoever joins a run with no look picked is told apart from those in it in the same way. A look already in the run SHALL not change when somebody who picked the same hair joins it. A kept run SHALL keep the look its host picked, not the one they were dealt. It changes only drawing. With exactly 1 player the usual look is the slot's own.

#### Scenario: The hair of the seat beside
- **GIVEN** a host who picked the hair that the second slot's usual look has, and a client who picked no look
- **WHEN** the client comes into the lobby
- **THEN** every peer shows the client with the same body and another hair, and the run spawns them so

#### Scenario: Twins who want to be
- **GIVEN** two friends who picked the same hair
- **WHEN** the run starts
- **THEN** both have it

#### Scenario: A kept run gone on with alone
- **GIVEN** a host who picked no look and was dealt another hair because of Papo's, in a run they left for later
- **WHEN** they go on with it with exactly 1 player aboard
- **THEN** they have their slot's usual look

#### Scenario: Exactly 1 player
- **GIVEN** exactly 1 player, offline, who picked no look
- **WHEN** the run starts
- **THEN** they have the first slot's usual look

## MODIFIED Requirements

### Requirement: Looks in the lobby
While the lobby is open the host SHALL send everybody aboard how each one looks, a look slot and a pinta per peer, inside the roster and under a key that is no peer, and send it again when somebody picks another look, at most once every 0.25 s. The slots SHALL be the ones the run's spawns will give ("Each friend keeps their place"), and so SHALL the looks: the one each picked, or where they picked none the one the host dealt ("Nobody is dealt a friend's hair"). A client SHALL check every look it receives (a slot from 0 to 3, a valid pinta, a peer in the roster) and drop the rest. A copy of the game that knows nothing of looks still reads the names. Solo sends nothing.

#### Scenario: Three aboard
- **GIVEN** a host with a look of their own and two clients in the lobby
- **WHEN** one client picks another look
- **THEN** all three know the three looks, and when the run begins each player spawns in the slot the lobby showed

#### Scenario: Somebody runs through the looks
- **WHEN** a client picks forty looks in a second
- **THEN** the others receive a handful of rosters and end with the last look picked

#### Scenario: A look that is not one
- **GIVEN** a roster whose looks name slot 99, a text that is no pinta and a peer who is not aboard
- **WHEN** a client reads it
- **THEN** the slot is brought to 3, the text becomes the slot's own look, and the stranger is dropped

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting
- **WHEN** they pick a look
- **THEN** their own lobby shows it and nothing is sent

### Requirement: Names aboard are told apart
When a joining player's cleaned name is one somebody aboard already has, capitals and accents aside (the ñ is a letter of its own), the host SHALL give them that name with the first number from 2 up that nobody aboard has, within the 16 characters (the name's end is cut to fit). The player who already had the name keeps it. A player who takes their own body back keeps the name they had. The name in the player's settings does not change. Solo has one player, whose name is never numbered.

#### Scenario: Two who kept the name offered
- **GIVEN** a host named Balsero
- **WHEN** a client named Balsero joins
- **THEN** both peers list Balsero and Balsero 2

#### Scenario: Solo
- **WHEN** one player named Balsero starts a solo run, offline
- **THEN** they are Balsero

#### Scenario: A removed friend joins again
- **GIVEN** a run in which Papo dropped and was removed
- **WHEN** Papo joins it again
- **THEN** every peer lists them as Papo, with no number

#### Scenario: With and without accents
- **GIVEN** a host named José Ángel
- **WHEN** a client named jose angel joins
- **THEN** both peers list José Ángel and jose angel 2

#### Scenario: Ñico and Nico
- **GIVEN** a host named Ñico
- **WHEN** a client named Nico joins
- **THEN** both keep their names

### Requirement: Whoever comes back looks the same
A player who comes back to a run they were in SHALL be drawn with the look slot they had in it, whatever the order the players come in: after they left or dropped and were taken out of it, and on another day in a run the host kept. The lobby's raft shows them so. The slot waits for them while there is another for somebody new ("Each friend keeps their place"); when somebody new holds it all the same, they get a free one. A run kept with no look slots deals them in the order the players come in. With exactly 1 player, offline, the look is the player's own as ever.

#### Scenario: Another day, in another order
- **GIVEN** a host who kept a run in which Papo came in before Yeny
- **WHEN** it is opened again and Yeny comes in before Papo
- **THEN** on the lobby's raft and in the run each one has the look they had
