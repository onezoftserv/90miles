## MODIFIED Requirements

### Requirement: A run that goes on without its player
When a client loses the host in a run or leaves it ("Salir de la partida", "Salir" on the window of a host's call, the window closed, a way back into the run that nobody answers), when its host leaves the run for later, or when a host or a lone player gives it up ("Abandonar viaje"), and the party has reached the second island or that player is dead, what the run was worth to them SHALL be counted in their profile at once, as it stands: points, counts, carried skills, recipes, keepsakes, the album, the mile and the log, as at a run's end. It names no ending and moves no Experiencia level. On their way to the title the summary SHALL show it, with the points they have by then, no line about the way off, and no companion lost who was still travelling. Whoever is alive reads "Sigue de viaje", but for the player who left and, in a run given up, everybody: "Llegó hasta aquí". For a player who was alive the heading and the log SHALL say why:

| | Heading | Log |
| --- | --- | --- |
| The line fell | "Se cayó la conexión" | "se cayó la conexión" |
| They left | "Hasta aquí por hoy" | "lo dejaste ahí" |
| The host left it for later | "Hasta aquí por hoy" | "quedó pa' otro día" |
| They gave it up | "Aquí lo dejaste" | "lo dejaste ahí" |

A run given up is over: no later run takes its count's place, whatever its seed. After any other of these, should the same player be in the same run (its seed) again when it closes, for good or cut short again, that count SHALL take the place of the first: one run in the log and in the number of runs, each island paid once (the points a full bank had no room for are not paid, so they are still owed), each count added once, each person met once, and the mile weighed against the runs before it. What was learned SHALL be carried once: in the body that was counted, the run's XP is weighed whole and what was paid is taken off; a new body (the first one's 90 s were over) sets out with what the first had learned, and what it learns is added. The same SHALL hold for a guest and a host that share one computer's profile, where a run the host gave up SHALL stay over whatever the guest's window counts of it after. When the first count's summary was never shown and the game has stayed open since, the later one SHALL tell its prizes, points and skills with its own (after a closed window it tells only what is new, and what the first one opened is in Recuerdos).

In another run they set out with what this one left them. A player who was alive on the first island has nothing to count and goes to the title. For the host and for a lone player, a run left for later or whose window was closed is not one of these: it waits for them, and counts when it ends; but one that has no file, because another window's run is in it, counts as given up when its window closes. A profile that could not be saved SHALL be saved once more when the summary is left and before its player goes into a run again; a count the disk never took was not paid, and that run's end pays and tells all of it. A guest SHALL be paid however the host goes: a crash, a lost line, "Abandonar viaje", "Guardar y salir" or a closed window. Giving a run up while the word that it is kept is still on its way SHALL show its summary like any other. The summary of a run a lone player gave up SHALL have "Otra vez", as after a death; a host's has only the way home. Nobody SHALL be paid twice for one of these, whoever leaves first.

#### Scenario: The host's game crashes
- **GIVEN** a host and a guest on the second island, the guest with two raft crossings counted
- **WHEN** the host's game is gone
- **THEN** the guest's profile has one more run, the points of two islands and the two crossings, and "Volver" shows the summary

#### Scenario: The host goes home
- **GIVEN** the same two on the second island
- **WHEN** the host gives the run up, or closes the window
- **THEN** the guest's profile has the run and the points of two islands, as if the host's game had crashed

#### Scenario: The run goes on another day
- **GIVEN** that guest, and a host who opens the run again
- **WHEN** the guest comes in, the party reaches the third island and the run ends
- **THEN** the guest's log has one entry for that run with three islands, the points of three islands in all, and every crossing counted once

#### Scenario: Going straight back
- **GIVEN** a guest on the host-lost screen on the second island
- **WHEN** they pick "Volver a entrar", get into the run again and it ends
- **THEN** their profile counts one run, and its summary tells the points of every island and whoever they met before the host was lost

#### Scenario: No way back
- **GIVEN** that guest, whose host is gone for good
- **WHEN** "Volver a entrar" cannot connect and they pick "Volver" on the join screen
- **THEN** the summary shows and the run counts, as if they had not tried

#### Scenario: Another body in the same run
- **GIVEN** a guest who had learned some Construcción and a recipe, whose own line fell for longer than the 90 s
- **WHEN** they get into the run again, learn 20 XP more and the run is lost
- **THEN** they set out with what the first body left them, and the next run starts with that and half of the 20, and the recipe

#### Scenario: Another run instead
- **GIVEN** a guest on the host-lost screen, whose host opens a new run
- **WHEN** "Volver a entrar" takes them into it
- **THEN** their player sets out with the skills the lost run left, and both runs count

#### Scenario: Dead, and the window closed
- **GIVEN** a guest whose player died on the second island while the others play on
- **WHEN** they close the window
- **THEN** their profile has the run, the points of two islands and what killed them

#### Scenario: A guest who leaves on their feet
- **GIVEN** a guest alive on the second island with 40 XP of Construcción
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the summary reads "Hasta aquí por hoy", their profile has the run, the points of two islands and half of the 40, and the others play on

#### Scenario: A full bank between two evenings
- **GIVEN** a guest with room for one more point who leaves on the second island and spends all they have before coming back
- **WHEN** the party reaches the third island and the run ends
- **THEN** the run has paid three islands' points in all, the one it paid first among them

#### Scenario: Two windows on one computer
- **GIVEN** a host and a guest on the second island in two windows that share one profile
- **WHEN** the host gives the run up and then the guest's window counts what it lost
- **THEN** the log has that run once, "lo dejaste ahí", its islands are paid once, and no title offers to go on with it

#### Scenario: Leaving twice and staying to the end
- **GIVEN** that guest, who comes back, leaves again, and comes back once more
- **WHEN** the party reaches the third island and the run ends
- **THEN** their profile has one run, the points of three islands and each XP weighed once

#### Scenario: Left for another evening
- **GIVEN** a host and a guest on the second island
- **WHEN** the host picks "Guardar y salir", and another evening both go on with it and the run ends on the third
- **THEN** the guest saw the summary the first evening with the points of two islands and the host did not, and in the end each profile has one run and the points of three

#### Scenario: A call that takes too long
- **GIVEN** a guest on the second island whose host's phone rang
- **WHEN** they press "Salir" on that window
- **THEN** the run counts and the summary shows, as when they leave from the menu

#### Scenario: The host gives it up
- **GIVEN** a host and a guest on the second island, the guest with the question of the run menu open
- **WHEN** the host confirms "Abandonar"
- **THEN** each profile has one more run and the points of two islands, and the host's summary has no "Otra vez"

#### Scenario: Solo
- **GIVEN** exactly one player, offline, on the second island of a run
- **WHEN** they abandon it
- **THEN** the summary reads "Aquí lo dejaste" with the points of two islands, the log says "lo dejaste ahí", no Experiencia level moves, the run is not offered again and "Otra vez" starts another

#### Scenario: Solo, a run hardly begun
- **GIVEN** exactly one player, offline, alive on the first island
- **WHEN** they abandon the run
- **THEN** the title shows and nothing is counted

#### Scenario: Solo, no room on the disk
- **GIVEN** exactly one player, offline, who gives up a run on the second island with the disk full, so the summary says that it could not be saved
- **WHEN** they make room and leave the summary, home or with "Otra vez"
- **THEN** the run is in the profile, once

#### Scenario: Solo, left for later
- **GIVEN** exactly one player, offline, on the second island
- **WHEN** they pick "Guardar y salir", go on with the run and then give it up
- **THEN** nothing is counted the first time, and one run the second

### Requirement: Restart from the summary
A 1-player run summary SHALL offer "Otra vez", which starts a fresh solo run at once (offline, with no title or lobby in between), beside "Volver al inicio". A co-op host's summary offers "Otra vez" too ("Rematch from a co-op summary"); a client's offers only "Volver al inicio", like the summary of a co-op host who gave the run up, since the party is gone, and a client's summary stays on screen when the host leaves.

#### Scenario: The solo buttons
- **GIVEN** a 1-player run that has ended
- **WHEN** the summary shows
- **THEN** "Otra vez" has the focus and "Volver al inicio" sits beside it

#### Scenario: The host leaves after the run
- **GIVEN** a client on its run summary
- **WHEN** the host goes back to the title
- **THEN** the client's summary stays, says the host closed the game, offers only "Volver al inicio", and that returns to the title

### Requirement: Rematch from a co-op summary
The summary of a co-op host whose run ended SHALL offer "Otra vez", with the focus, beside "Volver al inicio". It takes every player still connected to the lobby of a new run, with no one joining again (coop-networking "Rematch with the same party"). A client's summary shows the note "Esperando al anfitrión…" instead, with "Recuerdos" in focus. When the host picks "Otra vez", a client's summary SHALL stay up, with whatever it has open (the ending's scene, Recuerdos): the note turns to "Ya se está armando otro viaje. Mira lo tuyo con calma." ("Another run is getting ready. Take your time.") and "Al bote" ("To the boat") shows, in focus unless a page is open; it takes that player to the lobby they are already in. Until then the host's lobby SHALL read "(mirando lo que ganó)" ("(looking at what they won)") beside their name. If the host starts the run first, they go into it with everyone. What they choose or buy on that summary SHALL count for the new run. A host alone gets the same "Otra vez" and a lobby with only themselves; a solo run keeps its own "Otra vez" ("Restart from the summary").

#### Scenario: The co-op buttons
- **GIVEN** a host and a client whose run has ended
- **WHEN** their summaries show
- **THEN** the host's offers "Otra vez", with the focus, beside "Volver al inicio", and the client's offers "Recuerdos", with the focus, and "Volver al inicio", with the note "Esperando al anfitrión…"

#### Scenario: A host alone again
- **GIVEN** exactly 1 player hosting, with nobody joined, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the lobby shows with them alone and "Empezar viaje", on the port they already opened

#### Scenario: A friend still reading
- **GIVEN** a host and a client on their summaries, the client with its Recuerdos page open
- **WHEN** the host picks "Otra vez"
- **THEN** the client's page and summary stay, "Al bote" is on the summary, and the host's lobby lists them as "Papo (mirando lo que ganó)"; once they press it their lobby shows and the host's lists plain "Papo"

#### Scenario: The host does not wait
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host picks "Empezar viaje"
- **THEN** the client goes into the run with its HUD

#### Scenario: Picked after the call
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** they choose a keepsake there, press "Al bote", and the run starts
- **THEN** the keepsake is in their bag

#### Scenario: The host closes that lobby
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host closes the lobby
- **THEN** the summary stays with "El anfitrión cerró la partida." and no "Al bote"
