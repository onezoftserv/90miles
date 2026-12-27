## MODIFIED Requirements

### Requirement: Each friend keeps their place
In the lobby the host SHALL have look slot 0, or the one it had in the run that ended or in the kept one. Whoever comes in, to the lobby or to a run, SHALL get the slot they had the last time they were with this host, unless somebody aboard has it or somebody had it who has been here since the host opened the lobby, the lobbies of "Otra vez" included, or who belongs to the kept run; otherwise the lowest that nobody aboard has and that nobody who is away had, first of those of this party and then of other evenings; failing that, the lowest nobody aboard has. They SHALL keep it while they stay, whoever else leaves, and it SHALL be theirs again when they come back. The host tells them by the number of their game (`PlayerIdentity`), never by their name. The host's settings SHALL keep the slots of the twelve friends who played last with it, each from the moment they are in a run and however the game is then closed, so that each has the same colour another evening, in any order they come in; whoever was only in the lobby is not kept. A kept run deals the slots its own players had, and nobody else's before theirs. Nothing of this is sent. With exactly 1 player, offline, the slot is 0 and nothing is written.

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

### Requirement: Whoever comes back looks the same
A player who comes back to a run they were in SHALL be drawn with the look slot they had in it, whatever the order the players come in: after they left or dropped and were taken out of it, and on another day in a run the host kept. The lobby's raft shows them so. The slot waits for them while there is another for somebody new ("Each friend keeps their place"); when somebody new holds it all the same, they get a free one. A run kept with no look slots deals them in the order the players come in. With exactly 1 player, offline, the look is the player's own as ever.

#### Scenario: Another day, in another order
- **GIVEN** a host who kept a run in which Papo came in before Yeny
- **WHEN** it is opened again and Yeny comes in before Papo
- **THEN** on the lobby's raft and in the run each one has the look they had
