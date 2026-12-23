## MODIFIED Requirements

### Requirement: What the group has behind it
The lobby that follows "Otra vez" SHALL say, in place of "Otro viaje con el mismo grupo.", which trip of this group is about to start and the furthest mile it got to: "Viaje 3 de este grupo. Lo más lejos: milla 45." ("Trip 3 for this group. Farthest: mile 45."); for a group that never left the first cay, "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba." ("Trip 2 for this group. Farthest: Cuba is still in sight."); once the group has reached land, "Viaje 4 de este grupo, que ya sabe llegar.", and from its second landing on how many there are, "Viaje 6 de este grupo. Ya llegaron 2 veces." The host counts the runs that ended with them as host, in memory and in the file of a run left for later, and tells it to everybody who comes into that lobby, so every lobby says the same, that of somebody who came late or back included; whoever goes back to the title forgets it, until its host opens the run they left for later. The last mile is told only of a landing: a raft lost in the breakers got to the one before it, here, on the summary and in the profile, also one that kept mile 90 before this rule and never landed. A lobby with no run behind it says neither. Solo: exactly 1 player, offline, has no lobby and counts nothing.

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

#### Scenario: A trip in two evenings
- **GIVEN** a host and a client on their third trip together, left for later
- **WHEN** another evening they go on with it, it ends and the host picks "Otra vez"
- **THEN** the lobby says it is trip 4 of this group

#### Scenario: A host alone in two evenings
- **GIVEN** exactly 1 player hosting, on the second trip of a group whose others went home
- **WHEN** they leave it for later, go on with it alone, it ends and they pick "Otra vez"
- **THEN** the lobby says it is trip 3 of this group

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others by their place in the party, with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says which trip of the group is about to start ("What the group has behind it"), or "Otro viaje con el mismo grupo." in a game that has ended no run with it. Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves, and on the host's Down from any of the three SHALL go to "Empezar viaje", never to the button that closes the game. Solo never shows the lobby: a lone player has the same three on the run summary.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (hospeda), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre" and "Empezar viaje" focused

#### Scenario: The rematch lobby
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** both lobbies say that it is trip 2 of this group and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Quien esté a bordo vuelve al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

#### Scenario: One player goes on with the party's run
- **GIVEN** a host alone who left a party's run for later
- **WHEN** they go on with it from the title
- **THEN** the lobby's button reads "Seguir el viaje"

#### Scenario: Recuerdos in the lobby
- **GIVEN** exactly 1 player hosting, with a keepsake open and not chosen
- **WHEN** they open "Recuerdos" in the lobby, choose it, go back and start the run
- **THEN** the keepsake is in their bag, and "Recuerdos" had the focus when the page closed

#### Scenario: A careless press does not leave
- **GIVEN** a client whose lobby has just shown
- **WHEN** they press the accept button once
- **THEN** their oficio window opens and they are still aboard

### Requirement: The way back into a run
When a client loses the host during a run, the host-lost screen SHALL offer "Volver a entrar", with the focus, above "Volver". To a player who was alive it SHALL say that their body waits up to 90 seconds (30 once the others have crossed) if the game is still open, and that a host whose game closed can open the run again, which they then start on the shore, without what they did on that island. To one who had died it SHALL say in place of both that, if the run goes on, they go in as they were, to watch, and, if they have not come back yet in that run and there is another island ahead, that they come back to life on the next one. "Volver a entrar" joins the same host again through the join screen, which says how the try goes and keeps the address for another. A run its host left for later or called off says so instead (coop-networking "The host leaves a run for later", "The host calls a run off"), and one called off has no "Volver a entrar". With no host to go back to, or outside a run, the screen has "Volver" alone. Solo never shows it.

#### Scenario: One press back
- **GIVEN** a client that lost its host during a run
- **WHEN** the player presses "Volver a entrar"
- **THEN** the join screen shows the same address, connecting

#### Scenario: Leaving instead
- **WHEN** the player presses "Volver" or Esc
- **THEN** the title shows, after the summary of a run that counted ("A run that goes on without its player")

#### Scenario: Dead when the line fell
- **GIVEN** a client whose player died on the second island and has not come back yet in this run
- **WHEN** the host's line falls
- **THEN** the screen says that they go in to watch and come back to life on the next island, and says nothing of a body that waits

#### Scenario: Called off
- **GIVEN** a host and a client in a run
- **WHEN** the host confirms "Abandonar" and the client is told
- **THEN** the client's screen has "Volver" alone
