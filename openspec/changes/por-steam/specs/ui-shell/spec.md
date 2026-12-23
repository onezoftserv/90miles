## MODIFIED Requirements

### Requirement: The ways in, on the host's screens
In a copy with a platform, whoever hosts SHALL see which ways into the party are open, in the lobby and in the run, and open the one by address from both.

**The lobby.** With the address shut, a button to open it stands where the address row stands, and the button beside the note reads "Invitar amigos" and has the platform send the invitation; it is hidden while the platform cannot send one. If the platform's own window cannot open, the game shows its own list of friends ("Inviting a Steam friend"). With the address open, the address row is as in every copy, and the button beside the note reads "Invitar" and opens the page of the ways. Once the address opens, "Copiar invitación" has the focus, or "Empezar viaje" on a computer with no network.

**The page of the ways** opens from there and from "Invitar" in the host's run menu, which is there also with every way shut. It has large buttons, one under another: "Invitar amigos" while the platform can send an invitation; the one that opens the address, or with it open "Desde otra casa" and the one that shuts it; and "Volver". Opening the address there leaves the focus on "Desde otra casa".

**The line.** The lobby's note and the page's line say whatever is true of these, in this order: why a way failed, with the reason's own line, and after the platform's, with the address open, that friends come in by the address for now; that one is opening; that nobody can come in, with none open nor opening. When none is, the lobby has its usual note and the page no line.

A row that changes SHALL be seen at once, but never move the focus of a window that is open over the lobby. The plain copy and the phone SHALL see none of this: their lobby, run menu and window about other houses are as before. Solo never sees it.

| When | Español | English |
| --- | --- | --- |
| Opens the address, another way being open or opening | Abrir también por dirección | Open by address too |
| Opens the address, no other way being open | Abrir la entrada por dirección | Open the way in by address |
| Shuts the address | Cerrar la entrada por dirección | Close the way in by address |
| The platform can send an invitation | Invitar amigos | Invite friends |
| Heading of the page, and the lobby's button with the address open | Invitar | Invite |
| No way open or opening | Ahora mismo no puede entrar nadie. | Nobody can get in right now. |
| A way is opening | Abriendo la entrada… | Opening the way in… |
| The platform's way failed and the address is open | Por ahora, tu gente entra con la dirección. | For now, your friends come in with the address. |

#### Scenario: Exactly 1 player hosting, the address opened from the lobby
- **GIVEN** exactly 1 player hosting in a copy with a platform, its way open
- **WHEN** they press "Abrir también por dirección"
- **THEN** the address row stands in its place, "Copiar invitación" has the focus, and the other button reads "Invitar"

#### Scenario: One press for a friend of the platform
- **GIVEN** the same lobby with the address shut
- **WHEN** they press "Invitar amigos"
- **THEN** the platform is asked once to send the invitation, and with its own window working no window of the game opens

#### Scenario: Nobody can come in
- **GIVEN** a platform whose way failed to open, and the address shut
- **WHEN** the lobby shows
- **THEN** its note says why and "Ahora mismo no puede entrar nadie.", "Abrir la entrada por dirección" is there, "Invitar amigos" is not, and "Empezar viaje" still starts the trip

#### Scenario: The port is taken
- **GIVEN** UDP port 7777 taken by another program
- **WHEN** the host presses the button that opens the address
- **THEN** the note says that port 7777 could not be opened, the button stays, and pressing it again tries again

#### Scenario: In the run
- **GIVEN** exactly 1 player hosting in a run, with every way shut
- **WHEN** they open the run menu and press "Invitar"
- **THEN** the page says that nobody can come in and its button opens the address, and "Desde otra casa" leads to the window with the port that was really opened

#### Scenario: A way dies in the lobby
- **GIVEN** the oficio window open over the lobby
- **WHEN** one of the ways stops by itself
- **THEN** the window keeps its focus, and the note says it once the window is closed

#### Scenario: The plain copy
- **WHEN** a player hosts in a copy with no platform, or on the phone
- **THEN** no such button, page or line shows, and "Invitar" in the run opens the window about other houses

#### Scenario: Steam does not answer
- **GIVEN** exactly 1 player in the Steam copy, with Steam closed
- **WHEN** they pick "Hospedar partida"
- **THEN** the lobby has the address row with "Empezar viaje" focused, its note reads "Steam no responde. Por ahora, tu gente entra con la dirección.", and "Invitar amigos" is nowhere

## ADDED Requirements

### Requirement: Inviting a Steam friend
In the Steam copy "Invitar amigos" SHALL open Steam's own window with the list of friends, over the lobby or the run, for the party's lobby. Whether that window can open is asked at each press, because Steam says no during the first seconds of the game, and always where the player turned it off.

When it cannot, the game SHALL show a list of its own, over the lobby or as a view of the page of the ways: one button for each friend on the account's list who is not in the party's lobby, those playing something first and then by name. A name is shown as Steam has it and is never translated; one Steam does not know yet reads "Alguien de tu lista". A press sends the invitation at once, and that button says so and stays off while the window is open. "Volver", Esc and the gamepad's back button close it, and the focus goes back to "Invitar amigos". It stops nothing. When the party can send no more invitations, it closes.

| When | Español | English |
| --- | --- | --- |
| Heading | Invitar amigos | Invite friends |
| Beside a name, playing something | (jugando) | (playing) |
| A name Steam does not know yet | Alguien de tu lista | Someone on your list |
| On the button, once sent | Invitación mandada | Invitation sent |
| Steam could not send it | Steam no la pudo mandar. Prueba otra vez. | Steam couldn't send it. Try again. |
| Nobody to list | No hay nadie en tu lista de Steam para invitar. | There's nobody on your Steam list to invite. |
| Way out | Volver | Back |

Solo never sees either.

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting by Steam, whose window works
- **WHEN** they press "Invitar amigos"
- **THEN** Steam is asked once to open its window for this lobby, and the game's lobby stays as it was

#### Scenario: Steam's window turned off, with a gamepad alone
- **GIVEN** the same player with Steam's window turned off and three friends, one of them playing
- **WHEN** they press "Invitar amigos", then the first name, then the back button
- **THEN** the first name was the one who is playing, one invitation was sent, its button read "Invitación mandada", and the focus is on "Invitar amigos"

#### Scenario: Already here
- **GIVEN** Papo in the party's lobby
- **WHEN** the list opens
- **THEN** he is not in it

#### Scenario: The run goes on
- **GIVEN** a host in a run with a friend, and the list open from the run menu
- **WHEN** a minute passes
- **THEN** the run went on, as under any page of that menu

### Requirement: Words of the Steam copy
The Steam copy SHALL give its own hints on the title and its own note in the lobby ("Words for each way in"). An invitation that brings no name SHALL show on the join screen as "Alguien", and "Conectar" goes on trying the same party.

| Where | Español | English |
| --- | --- | --- |
| Title, on "Hospedar partida" | Abre una partida para hasta 4 jugadores. Tu gente de Steam entra con una invitación, desde cualquier casa. | Open a game for up to 4 players. Your Steam friends come in by invitation, from any house. |
| Title, on "Unirse" | Una invitación de Steam te mete en la partida sin escribir nada. Aquí se entra con una dirección. | A Steam invitation takes you straight into the game. Here you join with an address. |
| Lobby's note, Steam's way open | Dale a «Invitar amigos». Pueden entrar desde cualquier casa. | Press "Invite friends." They can join from any house. |
| Join screen, an invitation with no name | Alguien | Somebody |

The plain copy and the phone SHALL keep their sentences letter for letter. To exactly 1 player the hints are only words: nothing about Steam comes between them and "Jugar a solas".

#### Scenario: Exactly 1 player on the title
- **GIVEN** exactly 1 player on the title of the Steam copy, with Steam open or closed
- **WHEN** the focus goes over "Jugar a solas", "Hospedar partida" and "Unirse", in Spanish and in English
- **THEN** the first has the hint of every copy, the other two have the table's, and "Jugar a solas" starts the run offline

#### Scenario: Opened by Steam, and nobody answers
- **GIVEN** the game started by an invitation of which only the lobby is known
- **WHEN** the join fails and the player presses "Conectar"
- **THEN** the field read "Alguien", and the same lobby is tried again
