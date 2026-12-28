## MODIFIED Requirements

### Requirement: What a stop costs
"Guardar y salir" SHALL say first how many whole minutes this island has been played since it was reached or gone back to, or, under 3 minutes, that there is no better moment. A player who has played 25 minutes since they sat down, or since they last read it, SHALL read once, 8 seconds after an island begins, that it is a good moment to stop: the host and a solo player that everything up to there is saved, a guest that the host is who saves. While another window's run is in the file, so that nothing of this one is kept, the host or the solo player of this window SHALL NOT be told so, and it stays owed until the next island. A guest's game does not know what the host's file holds, so a guest reads their own line as always. It is not said while an invitation waits or is being asked about: the question ("An invitation during a run") says the same with something to choose.

#### Scenario: Solo, 22 minutes in
- **GIVEN** exactly 1 player, offline, 22 minutes into an island
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Llevas 22 minutos en esta isla."

#### Scenario: Just landed
- **GIVEN** a host whose party landed a minute ago
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Acaban de llegar a esta isla: es el mejor momento."

#### Scenario: Solo, a second window
- **GIVEN** exactly 1 player, offline, 25 minutes into a run whose file another window holds
- **WHEN** an island begins
- **THEN** nothing says that it is saved up to there; once the file is free, the next island says so

#### Scenario: Landing with an invitation waiting
- **GIVEN** exactly 1 player, offline, 30 minutes since they sat down, and an invitation that came at sea
- **WHEN** 8 seconds have passed on the new island
- **THEN** the question comes, beginning its line "Acabas de llegar a esta isla: es el mejor momento.", and the notice row does not say that it is a good moment to stop

## ADDED Requirements

### Requirement: An invitation during a run
An invitation that comes during a run SHALL ask, and SHALL never end the run by itself.

**Alone,** the question SHALL come at once and the run SHALL stand still while it is up: the run menu opens straight on it, as it does on the map. If the menu is open on its buttons the question comes over them; if a page, a conversation or a view of the menu is open, it waits until that is closed.

**With friends, and for whoever hosts with nobody aboard,** nothing SHALL stop and nothing SHALL open by itself. One line says it, once, when the player can read it: on the notice row, never over an alert. Whoever is dead or waits on the next shore has that row too, while they watch a friend. The question is then the first thing in the run menu whenever it stands open on its buttons, the one exception to "Run menu", which opens on "Seguir".

What is said in place of a question, such as that the party is full, goes on the notice row too, or on the menu's own line while the menu is open.

Under the question goes what leaving costs, in the words the game has for it: the lines of "Guardar y salir" for a lone player and for whoever hosts, and those of "Salir de la partida" for a guest, by how their player is and with "Te llevas lo que ganaste." first once the run counts ("Abandoning a run"). A run that is not being kept has a line of its own, one while it counts for nothing and another from the second island on or with the player dead, and whoever hosts one with somebody aboard reads one more. After them there is room for one more line, about the trip of the day, empty for now.

"Me quedo" SHALL be on the left, with the focus. Nothing pressed in the first 0.8 seconds SHALL answer the question or close it, with keys, gamepad, mouse or a finger, even if it is let go later. After that Esc, Start and the gamepad's back button are "Me quedo": the invitation is forgotten, and the player is back where they were, in the game or in the menu. An answer given while the player sleeps alone does not wake them. The map key does nothing while the question is up.

"Me uno" SHALL look at the party again (net-platform "A look before asking"), then keep a lone player's or a host's run as "Guardar y salir" does, or take a guest out as "Salir de la partida" does, and then join with no second question. A run that is not being kept can be left at any moment, as "Abandonar viaje" does, and is over, as the question says. A run that could not be written goes on and today's line says so; the invitation stays, and is asked about the next time the menu opens. The friends hear what they hear today when somebody leaves or the host puts the trip away or gives it up. Whoever leaves a run that counts and is not put down (a guest, or a run that is not being kept) reads its summary first, as when they leave by the menu (endings-progression "A run that goes on without its player"). It says what comes after, the join starts when they leave it, and a lone player's has no "Otra vez" then, the one exception to that requirement.

| When | Español | English |
|---|---|---|
| The one line, not alone | Yuni te invita a su partida. Abre el menú pa' contestar. | Yuni is inviting you to their game. Open the menu to answer. |
| The question | ¿Dejar este viaje y unirte a Yuni? | Leave this run and join Yuni? |
| Under it, a run not being kept that counts for nothing yet | Este viaje no se está guardando: si te vas, se pierde. | This run isn't being saved. If you leave, it's lost. |
| The same, once it counts | Este viaje no se está guardando: si te vas, se acaba. Te llevas lo que ganaste. | This run isn't being saved. If you leave, it's over. You keep what you won. |
| After either, whoever hosts with somebody aboard | La partida se cierra para todos. | The game closes for everyone. |
| The two buttons | Me quedo / Me uno | Stay / Join |
| While it looks again | Mirando si queda sitio… | Checking for room… |
| At the end of a summary's note, once the player has said yes | Al salir de aquí te unes a Yuni. | When you leave here, you join Yuni. |

#### Scenario: Alone, with a crab behind
- **GIVEN** exactly 1 player, offline, in a run with a crab chasing them
- **WHEN** Yuni's invitation comes
- **THEN** the run stands still under «¿Dejar este viaje y unirte a Yuni?» with "Me quedo" focused, and after "Me quedo" the crab and the clock go on from where they stopped

#### Scenario: Alone, yes
- **GIVEN** exactly 1 player, offline, 22 minutes into an island, with the question up
- **WHEN** they pick "Me uno" and there is room
- **THEN** the run is kept, the join screen shows "Yuni" with "Conectando…", no second question is asked, and if nobody answers the title has "Seguir el viaje"

#### Scenario: A press on its way
- **GIVEN** a player pressing accept again and again as the question comes up
- **WHEN** the presses of the first 0.8 seconds arrive, the last of them let go after that
- **THEN** the question is still up and nothing has been answered

#### Scenario: Asleep alone
- **GIVEN** exactly 1 player, asleep
- **WHEN** an invitation comes and they answer "Me quedo"
- **THEN** they are still asleep and the night goes on

#### Scenario: With friends
- **GIVEN** a guest with a crocodile beside them
- **WHEN** an invitation comes
- **THEN** one line says who invites them, no window opens and their player obeys as before; the next time they open the menu, the question is up first

#### Scenario: A guest leaves
- **GIVEN** a guest on the second island, on their feet, with the question up and "Te llevas lo que ganaste." at the start of its line
- **WHEN** they pick "Me uno" and there is room
- **THEN** the others play on, the guest's body waits up to 90 seconds, their summary reads "Hasta aquí por hoy" and ends its note "Al salir de aquí te unes a Yuni.", and "Volver al inicio" starts the join

#### Scenario: A guest leaves on the first island
- **GIVEN** a guest, alive, on the first island, with the question up
- **WHEN** they pick "Me uno" and there is room
- **THEN** the guest is joining Yuni at once, with no summary, and their body waits up to 90 seconds

#### Scenario: A dead guest leaves
- **GIVEN** a guest whose player is dead, watching the others
- **WHEN** they pick "Me uno" and there is room
- **THEN** their summary shows and ends its note "Al salir de aquí te unes a Yuni.", and "Volver al inicio" starts the join

#### Scenario: The disk is full
- **GIVEN** exactly 1 player, offline, and a run that cannot be written
- **WHEN** they pick "Me uno"
- **THEN** the run goes on, the notice row says "El viaje no se pudo guardar. ¿Queda espacio en el disco?", and the question is there the next time the menu opens

#### Scenario: A run not being kept
- **GIVEN** exactly 1 player, on the first island of a run that is not being kept because another one is still in its file
- **WHEN** an invitation comes, on land or at sea
- **THEN** the question comes with "Este viaje no se está guardando: si te vas, se pierde."

#### Scenario: A run not being kept, further on
- **GIVEN** exactly 1 player, offline, on the second island of such a run
- **WHEN** an invitation comes, they pick "Me uno" and there is room
- **THEN** the question said that they keep what they won, the summary reads "Aquí lo dejaste" and "Al salir de aquí te unes a Yuni." with no "Otra vez", the run is counted once, and "Volver al inicio" starts the join

### Requirement: When the run cannot be put down
While "Guardar y salir" would be refused to a lone player or to whoever hosts, the game SHALL not ask. One line SHALL say, once, that Yuni invites them and when it will ask; whoever opens the menu meanwhile SHALL read the same line in it. The game SHALL look about once a second whether the run can be put down, and do then as if the invitation had just come. After a landing it SHALL wait until the fade has cleared and 8 seconds have passed; whoever opens the menu before that is asked at once. If "Me uno" is picked and the run can no longer be put down, the window says so, with "Volver" as its only button, and the invitation waits. A guest puts nothing down, and is asked wherever they are, and so is a player whose run is not being kept.

| Why | Español | English |
|---|---|---|
| On the open sea, with nobody else aboard | Yuni te invita, pero en alta mar no hay dónde parar. Al tocar tierra te pregunto. | Yuni's inviting you, but you can't stop on the open sea. I'll ask you on land. |
| Hosting, with somebody at sea or already on the next shore | Yuni te invita, pero el grupo va a medio camino. Cuando lleguen todos te pregunto. | Yuni's inviting you, but the party is halfway across. I'll ask when everybody's there. |
| The patrol has the player | Yuni te invita, pero con la patrulla encima no se puede. Cuando salgas de esta te pregunto. | Yuni's inviting you, but not with the patrol on top of you. I'll ask when you're out of this. |
| The patrol has somebody else | Yuni te invita, pero la patrulla tiene a alguien. Cuando salgan de esta te pregunto. | Yuni's inviting you, but the patrol has somebody. I'll ask when you're all out of this. |
| The player is on the ground | Yuni te invita, pero así no: primero levántate. Después te pregunto. | Yuni's inviting you, but not like this: get up first. Then I'll ask. |
| Somebody else is on the ground | Yuni te invita, pero hay alguien en el suelo. Cuando se levante te pregunto. | Yuni's inviting you, but somebody is down. I'll ask once they're up. |

#### Scenario: Alone at sea
- **GIVEN** exactly 1 player, offline, crossing
- **WHEN** an invitation comes, and they land two minutes later
- **THEN** the notice row says that the game will ask on land, the crossing goes on, and the question comes 8 seconds after landing with the fade cleared

#### Scenario: On the next shore
- **GIVEN** a host already on the next shore, with a friend still at sea
- **WHEN** an invitation comes
- **THEN** the notice row says that the party is halfway across, and never speaks of the open sea

#### Scenario: Somebody falls while the host thinks
- **GIVEN** a host with the question up in the menu
- **WHEN** a friend goes down and the host picks "Me uno"
- **THEN** the window says that somebody is down, the run goes on, and the question comes back in the menu once they are up

#### Scenario: A guest at sea
- **GIVEN** a guest crossing with the party
- **WHEN** an invitation comes and they open the menu
- **THEN** the question is asked

### Requirement: An invitation with no run under way
In a lobby that has opened, and on the summary of a party whose host is still there, an invitation SHALL ask before the player leaves the party. The summary of a run they have left is not one of these: they are out already. After losing the host during a run, while the player's body may still be waiting for them, an invitation to that same party SHALL go straight in, and one to another SHALL ask. If the host put the trip away or put the player out, if the player was dead, or if the 90 seconds have passed, no body waits: there is nothing to ask about and either goes straight in. With no run under way, one kept from before is asked about in a lobby or on the title, nowhere else.

The question SHALL be one window over the screen, which holds still under it, with the buttons, the focus and the first 0.8 seconds of "An invitation during a run". It SHALL wait until no other window covers the screen and the summary takes presses. When the screen under it goes away by itself (the trip starts, the host is lost), the window goes with it and the invitation stays. A party that is full, gone or of another version is said in the same window, with "Volver" as its only button. A question about an invitation kept from before also says how long ago it came.

| When | Español | English |
|---|---|---|
| Lobby, and a party's summary | ¿Salir de este grupo y unirte a Yuni? | Leave this party and join Yuni? |
| Host lost, and the title | ¿Unirte a Yuni? | Join Yuni? |
| Under it, host lost | Puede que tu cuerpo te espere todavía en la partida donde estabas. | Your body may still be waiting for you in the game you were in. |
| Under it, kept from before, under 2 minutes | La invitación llegó hace un momento. | The invitation came a moment ago. |
| Under it, kept from before | La invitación llegó hace 12 minutos. | The invitation came 12 minutes ago. |

Whoever hosts a lobby with somebody aboard also reads today's "Quien esté a bordo vuelve al inicio."

#### Scenario: Hosting an empty lobby
- **GIVEN** exactly 1 player, hosting, alone in the lobby
- **WHEN** an invitation comes
- **THEN** the window asks «¿Salir de este grupo y unirte a Yuni?» with no line about the others, and "Me quedo" leaves the lobby open as it was

#### Scenario: The trip starts under the question
- **GIVEN** a guest in the lobby with the question up
- **WHEN** the host starts the trip
- **THEN** the window goes, the run starts, and the invitation is told and asked about as in any run

#### Scenario: The host is lost, and invites again
- **GIVEN** a guest on the host-lost screen after losing the host in a run
- **WHEN** an invitation to that same party comes
- **THEN** the join screen shows, connecting, with no question

#### Scenario: The host is lost, and somebody else invites
- **GIVEN** the same screen, 20 seconds after the loss
- **WHEN** an invitation to another party comes
- **THEN** the window asks «¿Unirte a Yuni?» and says that the player's body may still be waiting

#### Scenario: The host put the trip away
- **GIVEN** a guest on the host-lost screen that says the trip is kept
- **WHEN** an invitation comes
- **THEN** the join starts with no question, after the summary if there is one to read

### Requirement: Back to the party one left
When a guest whose player is alive leaves a run by "Me uno", or takes an invitation to another party after losing their host during a run, and the new party cannot be joined, the join screen SHALL offer "Volver a entrar" while the 90 seconds of that player's body last, which count from when they left and go on while they read their summary. It stands in a row of its own and has the focus, the one exception to "Join screen", which focuses "Conectar" or "Toc, toc". After the reason the screen says that the body may still be waiting. The button joins the party they left, and goes when the 90 seconds have passed. A lone player and a host have no such button: their run is on the title, or over if it was not being kept. Nor has whoever was put out, whose host put the trip away, or who left as the last one playing and already down, whose run ends as they go.

| When | Español | English |
|---|---|---|
| After the reason | Puede que tu cuerpo te espere todavía en la partida donde estabas. | Your body may still be waiting for you in the game you were in. |
| The button (today's) | Volver a entrar | Rejoin |

#### Scenario: Nobody answers
- **GIVEN** a guest who left a run for Yuni's party 30 seconds ago, their summary read
- **WHEN** that join fails
- **THEN** the join screen says why, and "Volver a entrar" has the focus and joins the party they left, where their body is still theirs

#### Scenario: Too late
- **GIVEN** the same screen, left alone until the 90 seconds pass
- **WHEN** they do
- **THEN** "Volver a entrar" goes, and "Conectar" has the focus if it was on it

#### Scenario: From a run of one's own
- **GIVEN** exactly 1 player who left their own run for Yuni's party
- **WHEN** that join fails
- **THEN** the join screen has no "Volver a entrar", and on the title "Seguir el viaje" goes on with the run
