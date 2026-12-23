## MODIFIED Requirements

### Requirement: A run that goes on without its player
When a client loses the host in a run or leaves it ("Salir de la partida" or the window closed), or a host or a lone player gives it up ("Abandonar viaje"), and the party has reached the second island or that player is dead, what the run was worth to them SHALL be counted in their profile at once, as it stands: points, counts, carried skills, recipes, keepsakes, the album, the mile and the log, as at a run's end. It names no ending and moves no Experiencia level. On their way to the title the summary SHALL show it, with the points they have by then and no line about the way off. Whoever is alive reads "Sigue de viaje", but for the player who left and, in a run given up, everybody: "Dejó el viaje". For a player who was alive the heading and the log SHALL say why: "Se cayó la conexión" and "se cayó la conexión", or "Hasta aquí por hoy" for whoever left and "Aquí lo dejaste" for whoever gave it up, both "lo dejaste ahí" in the log.

A run given up is over: no later run takes its count's place, whatever its seed. After any other of these, should the same player be in the same run (its seed) again when it closes, for good or cut short again, that count SHALL take the place of the first: one run in the log and in the number of runs, each island paid once, each count added once, each person met once, and the mile weighed against the runs before it. What was learned SHALL be carried once: in the body that was counted, the run's XP is weighed whole and what was paid is taken off; a new body (the first one's 90 s were over) sets out with what the first had learned, and what it learns is added. The same SHALL hold for a guest and a host that share one computer's profile. When the first count's summary was never shown, the later one SHALL tell its prizes, points and skills with its own.

In another run they set out with what this one left them. A player who was alive on the first island has nothing to count and goes to the title. A run that its host or its lone player left for later, or closed the window on, is not one of these: it waits, and counts when it ends. The summary of a run a lone player gave up SHALL have "Otra vez", as after a death; a host's has only the way home. Nobody SHALL be paid twice for one of these, whoever leaves first.

#### Scenario: The host's game crashes
- **GIVEN** a host and a guest on the second island, the guest with two raft crossings counted
- **WHEN** the host's game is gone
- **THEN** the guest's profile has one more run, the points of two islands and the two crossings, and "Volver" shows the summary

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

#### Scenario: Leaving twice and staying to the end
- **GIVEN** that guest, who comes back, leaves again, and comes back once more
- **WHEN** the party reaches the third island and the run ends
- **THEN** their profile has one run, the points of three islands and each XP weighed once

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

#### Scenario: Solo, left for later
- **GIVEN** exactly one player, offline, on the second island
- **WHEN** they pick "Guardar y salir", go on with the run and then give it up
- **THEN** nothing is counted the first time, and one run the second
