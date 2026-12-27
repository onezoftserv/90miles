## MODIFIED Requirements

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others by their place in the party ("The lobby's raft"), with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says which trip of the group is about to start ("What the group has behind it"), or "Otro viaje con el mismo grupo." in a game that has ended no run with it. While somebody else is aboard, the row of "Empezar viaje" and "Cerrar partida" SHALL also have "Sacar del grupo" between them, on the host's lobby only ("Putting somebody out"). Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves, and on the host's Down from any of the three SHALL go to "Empezar viaje", never to the button that closes the game. Solo never shows the lobby: a lone player has the same three on the run summary.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (hospeda), Papo, Libre and Libre, and only Yuni's has "Empezar viaje" and "Sacar del grupo"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre", "Empezar viaje" focused and no "Sacar del grupo"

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

#### Scenario: Exactly 1 player hosting, with a controller
- **GIVEN** exactly 1 player hosting, with the focus on "Tu pinta"
- **WHEN** they push Down
- **THEN** the focus is on "Empezar viaje"

### Requirement: Run menu
The run menu SHALL offer "Seguir", "Libreta" (libreta-page, "Libreta page"), "Mapa" (el-mapa, "The map page"), "Ajustes", "Controles" and "Abandonar viaje", with "Seguir" focused when it opens. Its tab reads "Pausa" in solo and "Menú" in co-op, with "La partida sigue." under it. "Ajustes" and "Controles" open inside it in the dark run look, and Ajustes holds every setting but the name. Esc and the gamepad back button close one layer: an open view, else the menu. Solo and the host of a co-op run also have "Guardar y salir". The host's "Invitar" ("Inviting from another house") and, while somebody else is in the run, "Sacar" ("Putting somebody out") SHALL share one row, half of it each; whichever stands alone has the whole row, and with neither there is no row. Coming or going while the menu is open changes the row at once, and a focus that was on "Sacar" goes to "Invitar", or to "Seguir" without it. On a phone each stands among the other buttons instead (phone-play "The title, the lobby and the pause menu for a finger"). Solo and clients have neither.

#### Scenario: Solo menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** the menu shows "Pausa" and the seven buttons with "Seguir" focused, and the simulation is frozen

#### Scenario: Co-op menu
- **GIVEN** a host with a client in a run
- **WHEN** the host presses Start on the gamepad
- **THEN** the host's menu shows "Menú", the line "La partida sigue." and "Guardar y salir", which the client's menu lacks, and nothing pauses

#### Scenario: Settings from a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Ajustes" and ticks "Sin malas palabras"
- **THEN** the setting is saved and applies at once, the view is a dark window with no name field, and Esc returns to the menu with "Ajustes" focused

#### Scenario: Esc closes one layer
- **GIVEN** a solo run with the run menu open on "Controles"
- **WHEN** the player presses Esc twice
- **THEN** the first press returns to the menu and the second closes it and resumes the run

#### Scenario: Seguir
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Seguir"
- **THEN** the menu closes and the run goes on from where it stopped

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting a run with its port open and nobody else in it
- **WHEN** they open the run menu
- **THEN** "Invitar" has the whole row and there is no "Sacar"

#### Scenario: A friend comes in while the menu is open
- **GIVEN** that host, with the run menu open
- **WHEN** Papo comes into the run
- **THEN** "Invitar" and "Sacar" share the row, the focus stays where it was, and the menu lies inside the 640×360 view in both languages

### Requirement: The way back into a run
When a client loses the host during a run, the host-lost screen SHALL offer "Volver a entrar", with the focus, above "Volver". To a player who was alive it SHALL say that their body waits up to 90 seconds, or up to 30 when they were still on the island and everybody else alive already waited on the next shore, if the game is still open, and that a host whose game closed can open the run again, which they then start on the shore, without what they did on that island. To one who had died it SHALL say in place of both that, if the run goes on, they go in as they were, to watch, and, if they have not come back yet in that run and there is another island ahead, that they come back to life on the next one. "Volver a entrar" joins the same host again through the join screen, which says how the try goes and keeps the address for another. A run its host left for later or called off says so instead (coop-networking "The host leaves a run for later", "The host calls a run off"), and one called off has no "Volver a entrar". Somebody the host put out is offered no way back ("The screen of somebody put out"). With no host to go back to, or outside a run, the screen has "Volver" alone. Solo never shows it.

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

#### Scenario: The others were already across
- **GIVEN** Papo alone on the island, with Yuni and chela on the next shore
- **WHEN** his line goes
- **THEN** his screen says up to 30 seconds

#### Scenario: The line falls at sea
- **GIVEN** everybody else waiting on the next shore, and Papo on his own crossing
- **WHEN** his line falls
- **THEN** his screen says up to 90 seconds

## ADDED Requirements

### Requirement: Putting somebody out
Whoever hosts SHALL be able to put any other player out of the group, from the lobby ("Sacar del grupo") and from the run menu ("Sacar"): also one who is dead, whose connection dropped and whose body still waits, or who is on the phone. With one other aboard the button SHALL go straight to the question. With two or three it opens a small window first, "¿A quién?", with a button for each name and "Volver". A name is shown as its seat or its row shows it, and is never translated.

The question SHALL name the player and say what follows, with the focus on "Cancelar". "Cancelar", Esc and the gamepad's back button go back to the names if there were several, else to the button it came from. Nobody votes, no reason is asked and there is no undo.

| When | Español | English |
| --- | --- | --- |
| Button in the lobby | Sacar del grupo | Remove from the party |
| Button in the run menu, and the one that does it | Sacar | Remove |
| Window with two or three others | ¿A quién? | Who? |
| Its way out | Volver | Back |
| Question | ¿Sacar a %s del grupo? | Remove %s from the party? |
| Under it, in a run | Lo que lleva se queda aquí, y no puede volver a entrar en esta partida. | What they carry stays here, and they can't come back into this game. |
| Under it, in a lobby | No puede volver a entrar en esta partida. | They can't come back into this game. |
| Before it, in a run where every other player, whoever hosts too, is dead | Nadie más queda en pie: el viaje se acaba aquí. | Nobody else is standing: the run ends here. |
| On the menu's line, while a capture plays | Ahora no: espera a que pase esto. | Not now: wait until this is over. |

The window and the question SHALL keep to the player and not to the connection: one who drops and comes back to their body while it is open is still the one it asks about. When that player is gone the question closes by itself, its window with it, and nobody is put out in their place. The names, while they show, follow who is aboard, and the window closes with the last of them. What stands under the question follows the run while it is open. While a capture plays in front of the party, "Sacar" SHALL ask nothing and the menu's line says to wait; one that begins with the question open makes "Sacar" do the same.

Once it is done, everybody still aboard, whoever hosts included, SHALL read one line: on the notice row in a run, on a line of its own in a lobby, until somebody boards or leaves.

| When | Español | English |
| --- | --- | --- |
| Somebody was put out | %s ya no está en el grupo. | %s is no longer in the party. |

Solo and a host alone have nobody to put out and see none of this.

#### Scenario: One friend, in the lobby
- **GIVEN** a host with Yuni in the lobby
- **WHEN** the host picks "Sacar del grupo"
- **THEN** "¿Sacar a Yuni del grupo?" shows with "No puede volver a entrar en esta partida." under it and "Cancelar" focused, and "Sacar" leaves one seat more reading "Libre" and the line "Yuni ya no está en el grupo."

#### Scenario: Two friends, with a gamepad alone
- **GIVEN** a host in a run with Yuni and Papo
- **WHEN** they pick "Sacar", then "Papo", then "Cancelar", then "Volver"
- **THEN** they read "¿Sacar a Papo del grupo?", go back to the two names, and then to the run menu with "Sacar" focused, with both still in the run

#### Scenario: They come back while the question is open
- **GIVEN** the question open in a run about Yuni, whose line has just dropped
- **WHEN** she takes her body back, and the host picks "Sacar"
- **THEN** Yuni is the one put out

#### Scenario: They go while the question is open
- **GIVEN** the question open in a lobby about Yuni, with Papo also aboard
- **WHEN** Yuni leaves by herself
- **THEN** the question closes, nobody is put out, and the focus is on "Sacar del grupo"

#### Scenario: It would end the run
- **GIVEN** a host whose player is dead, with Yuni alone still up
- **WHEN** they pick "Sacar"
- **THEN** the line begins "Nadie más queda en pie: el viaje se acaba aquí."

#### Scenario: While a capture plays
- **GIVEN** a host and a friend in a run, and the scene of a capture playing
- **WHEN** the host picks "Sacar" in the run menu
- **THEN** the menu says "Ahora no: espera a que pase esto." and no question opens

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they look at the lobby, start the run and open the run menu
- **THEN** neither has a button to put anybody out

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, in a run
- **WHEN** they open the run menu
- **THEN** there is no "Sacar" and no "Invitar"

### Requirement: The screen of somebody put out
Whoever is put out SHALL see the lost-host window with these words and "Volver" alone, whether they were in the lobby or in a run:

| When | Español | English |
| --- | --- | --- |
| Title | Fuera del grupo | Out of the party |
| What happened | Quien hospeda te sacó del grupo. | The host removed you from the party. |
| What next | Vuelve al inicio para jugar a solas o con otro grupo. | Go back to the title to play solo or with another party. |
| Note of the summary, on the way to the title or still on the screen from the run before | Quien hospeda te sacó del grupo. Lo que ganaste es tuyo. | The host removed you from the party. What you won is yours. |
| Their own row on that summary, if they were alive | %s: Fuera del grupo | %s: Out of the party |

No screen SHALL invite them back to that game: no "Volver a entrar", no joining again when a phone comes back from a call, no words on the join screen about a host who is not back yet, and no line on the title about whose computer has their run ("Whose computer has the run"). The last address stays written on the join screen, as whatever they last typed; the host's game answers there ("Refused for the rest of the party", coop-networking). What their run was worth is counted and shown (endings-progression "A run that goes on without its player").

Somebody whose game could not hear it (their line had dropped) sees a lost host, as ever, and learns it when they try to come back: the join screen says it, and from then on nothing invites them either (only the title of one who closed the game in between may still speak of that run). Solo and whoever hosts never see this.

#### Scenario: Out of a run
- **GIVEN** Yuni in a run on the second island, as a guest
- **WHEN** the host puts her out
- **THEN** her window says "Quien hospeda te sacó del grupo." with only "Volver", focused, and "Volver" shows her summary with "Lo que ganaste es tuyo." and then a title that says nothing of that run

#### Scenario: Out of the lobby
- **GIVEN** Yuni in the lobby, with her look window open
- **WHEN** the host puts her out
- **THEN** the same window shows, "Volver" goes straight to the title, and the game is offline

#### Scenario: Still reading how it went
- **GIVEN** Yuni on her summary while the others are already in the next lobby
- **WHEN** the host puts her out
- **THEN** her summary stays with its note changed and without "Al bote"

#### Scenario: Her line had dropped
- **GIVEN** Yuni, whose line dropped, on the lost-host window with "Volver a entrar"
- **WHEN** the host puts her out and she picks "Volver a entrar"
- **THEN** the join screen says that whoever hosts put her out, and the summary she sees on her way to the title does not invite her back

#### Scenario: Exactly 1 player, offline afterwards
- **GIVEN** somebody put out, back on the title
- **WHEN** they pick "Jugar a solas"
- **THEN** a run starts for exactly 1 player, offline, as ever
