## MODIFIED Requirements

### Requirement: What the group has behind it
The lobby that follows "Otra vez" SHALL say, in place of "Otro viaje con el mismo grupo.", which trip of this group is about to start and the furthest mile it got to: "Viaje 3 de este grupo. Lo más lejos: milla 45." ("Trip 3 for this group. Farthest: mile 45."); for a group that never left the first cay, "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba." ("Trip 2 for this group. Farthest: Cuba is still in sight."); once the group has reached land, "Viaje 4 de este grupo, que ya sabe llegar.", and from its second landing on how many there are, "Viaje 6 de este grupo. Ya llegaron 2 veces." The host counts the runs that ended with them as host, in memory only, and tells it to everybody who comes into that lobby, so every lobby says the same, that of somebody who came late or back included; whoever goes back to the title forgets it. The last mile is told only of a landing: a raft lost in the breakers got to the one before it, here, on the summary and in the profile, also one that kept mile 90 before this rule and never landed. A lobby with no run behind it says neither. Solo: exactly 1 player, offline, has no lobby and counts nothing.

#### Scenario: The second trip
- **GIVEN** a host and a client whose first run ended on the first cay
- **WHEN** the host picks "Otra vez" and the client "Al bote"
- **THEN** both lobbies say it is trip 2 of this group, and that Cuba is still in sight

#### Scenario: Somebody who sailed with another group
- **GIVEN** a client whose game had ended five runs with somebody else before it joined this host
- **WHEN** the first run with this host ends and the host picks "Otra vez"
- **THEN** both lobbies say it is trip 2 of this group

#### Scenario: Back to the lobby after the call
- **GIVEN** a client who went back to the title after the first run, and a host who then picked "Otra vez"
- **WHEN** the client joins that host again before the run starts
- **THEN** their lobby says it is trip 2 of this group, as the host's does

#### Scenario: Whoever goes home
- **GIVEN** a client in that lobby
- **WHEN** they go back to the title and host a game of their own
- **THEN** its lobby says nothing of trips

#### Scenario: A run alone
- **GIVEN** exactly 1 player, offline, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the next run starts, and no trip was counted

#### Scenario: A group that keeps making it
- **GIVEN** a host and a client who have landed together twice in five runs
- **WHEN** the host picks "Otra vez" and the client "Al bote"
- **THEN** both lobbies read "Viaje 6 de este grupo. Ya llegaron 2 veces."
