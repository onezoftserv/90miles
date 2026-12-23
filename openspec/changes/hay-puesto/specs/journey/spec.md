## ADDED Requirements

### Requirement: Somebody wants a lift
In a run whose forks have a small print ("The small print of a heading"), somebody SHALL wait for a lift at the arrow of one of islands 2, 3 and 4, each as likely (data, while the game has three passengers: one a run): one of the passengers the game has a file for, bound for one of the two islands offered there, each as likely. Where, who and where to SHALL come from the run's number alone, by dice of their own: who, by the highest of one roll each. So a passenger added to the game later takes a share and changes nobody else's deal, and everybody who plays that number finds the same one. Nobody SHALL be dealt to the island where the number deals somebody for the raft ("Somebody has your raft" of `escape-routes`), to the secret cay, or to run number 0; and the man who knows is not dealt to a heading with `lancha`, whose sea has been swept before you: the next one of the roll is, and when there is none, nobody.

Dealing a passenger SHALL change no island, no print, no sea and nobody else of the run. Once a passenger has been landed they SHALL not wait again in that run, also when the party is sent back to an island before; one who was caught with the party SHALL be waiting again where they were. With exactly 1 player, offline, the same.

#### Scenario: Solo, how often
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** none without a small print deals a passenger, and each of the others deals exactly one, never on the stop of the raft's man; each of the three is in 28 to 38 of 100 of them; and the man who knows is never bound for a heading with `lancha`

#### Scenario: Solo, one more changes nobody
- **GIVEN** 20,000 run numbers and a fourth passenger's file added
- **WHEN** each is asked again
- **THEN** every number that does not deal the fourth deals who it dealt before, at the same arrow and to the same island

#### Scenario: Solo, everything else as it was
- **GIVEN** a run number that deals a passenger to island 2
- **WHEN** its islands, prints and seas are compared with the passengers held off
- **THEN** they are the same, piece by piece

#### Scenario: Solo, landed and sent back
- **GIVEN** one offline player who took the man with the pig from island 2 to island 3 and was caught on that beach
- **WHEN** island 2 begins again
- **THEN** nobody waits at its arrow

#### Scenario: Solo, caught together
- **GIVEN** one offline player caught with the groom aboard on the crossing out of island 3
- **WHEN** they begin island 2 again and come back to island 3
- **THEN** nobody waits at the arrow of island 2, and the groom waits at the arrow of island 3, bound for the same island
