## ADDED Requirements

### Requirement: The ways in, on the host's screens
In a copy with a platform, whoever hosts SHALL see which ways into the party are open, in the lobby and in the run, and open the one by address from both.

**The lobby.** With the address shut, a button to open it stands where the address row stands, and the button beside the note reads "Invitar amigos" and has the platform send the invitation; it is hidden while the platform cannot send one. With the address open, the address row is as in every copy, and the button beside the note reads "Invitar" and opens the page of the ways. Once the address opens, "Copiar invitación" has the focus, or "Empezar viaje" on a computer with no network.

**The page of the ways** opens from there and from "Invitar" in the host's run menu, which is there also with every way shut. It has large buttons, one under another: "Invitar amigos" while the platform can send an invitation; the one that opens the address, or with it open "Desde otra casa" and the one that shuts it; and "Volver". Opening the address there leaves the focus on "Desde otra casa".

**The line.** The lobby's note and the page's line say whatever is true of these, in this order: why a way failed, with the reason's own line; that one is opening; that nobody can come in, with none open nor opening. When none is, the lobby has its usual note and the page no line.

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

#### Scenario: Exactly 1 player hosting, the address opened from the lobby
- **GIVEN** exactly 1 player hosting in a copy with a platform, its way open
- **WHEN** they press "Abrir también por dirección"
- **THEN** the address row stands in its place, "Copiar invitación" has the focus, and the other button reads "Invitar"

#### Scenario: One press for a friend of the platform
- **GIVEN** the same lobby with the address shut
- **WHEN** they press "Invitar amigos"
- **THEN** the platform is asked once to send the invitation, and no window of the game opens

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

### Requirement: Shutting the address asks first
"Cerrar la entrada por dirección" SHALL shut it at once when nobody aboard came by it. When somebody did, playing or with their body still waiting, it SHALL first ask in the usual question box, with their names and the focus on "Cancelar". Nobody who came by another way is named. When somebody the question does not name has come in by the address while it was up, "Cerrar" SHALL shut nothing and ask again with the names of now. After it, the page stays with the button that opens the address again in focus.

| When | Español | English |
| --- | --- | --- |
| The question | ¿Cerrar la entrada por dirección? | Close the way in by address? |
| In the lobby, one | %s entró por ahí y se queda fuera: solo puede volver por otra entrada. | %s came in that way and will be cut off. They can only get back in another way. |
| In the lobby, several | %s entraron por ahí y se quedan fuera: solo pueden volver por otra entrada. | %s came in that way and will be cut off. They can only get back in another way. |
| In a run, one | %s entró por ahí y se queda fuera. Su cuerpo espera un momento, y solo puede volver por otra entrada. | %s came in that way and will be cut off. Their body waits a moment, and they can only get back in another way. |
| In a run, several | %s entraron por ahí y se quedan fuera. Sus cuerpos esperan un momento, y solo pueden volver por otra entrada. | %s came in that way and will be cut off. Their bodies wait a moment, and they can only get back in another way. |
| Between the last two names | " y " | " and " |
| The same, before a name that begins with the sound of "i": I, Hi but not Hie or Hia, Y and a consonant | " e " | " and " |
| The action | Cerrar | Close |

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting with the address open
- **WHEN** they press the button that shuts it
- **THEN** it is shut with no question

#### Scenario: Somebody playing and somebody waiting
- **GIVEN** a run with Papo in by address, Dayana dropped 30 seconds ago who had come by address, and Robertico in by the platform
- **WHEN** the host asks to shut the address
- **THEN** the question names "Papo y Dayana" and "Cancelar" has the focus, and pressing it changes nothing

#### Scenario: Somebody comes in while it asks
- **GIVEN** the question up, with Papo's name
- **WHEN** Ileana comes in by address and the host presses "Cerrar"
- **THEN** nothing is shut, and the question now names "Papo e Ileana", with "Cancelar" in focus

#### Scenario: Back by the other way
- **GIVEN** a friend who came by address, dropped, and came back through the platform
- **WHEN** the host shuts the address
- **THEN** that friend is not named and plays on

### Requirement: Words for each way in
A backend's profile SHALL be able to give, as Spanish and English pairs, its own lobby note and its own two hints on the title, for "Hospedar partida" and for "Unirse"; empty, the shipped sentence stays ("Title screen"). In a copy with a platform, the lobby's note while the address is open is the one of the address, and otherwise the platform's. The lines about a trip that waits still come before the hint. With exactly 1 player these are only words on the title: nothing of a platform is asked.

#### Scenario: A profile with its own hints
- **GIVEN** a platform's profile with both hints
- **WHEN** the title shows, in Spanish and in English, and each button has the focus
- **THEN** the profile's hint shows in that language, and nothing says "por IP" or "UDP"

#### Scenario: The shipped copy, exactly 1 player
- **WHEN** the title and the lobby show in the plain copy
- **THEN** their sentences are letter for letter those of before, in both languages and on the phone

## MODIFIED Requirements

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others by their place in the party ("The lobby's raft"), with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first or, with the way in by address shut, the button that opens it ("The ways in, on the host's screens"); then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says which trip of the group is about to start ("What the group has behind it"), or "Otro viaje con el mismo grupo." in a game that has ended no run with it. While somebody else is aboard, the row of "Empezar viaje" and "Cerrar partida" SHALL also have "Sacar del grupo" between them, on the host's lobby only ("Putting somebody out"). Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves, and on the host's Down from any of the three SHALL go to "Empezar viaje", never to the button that closes the game. Solo never shows the lobby: a lone player has the same three on the run summary.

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

### Requirement: Join screen
The join screen SHALL take a host's IP or name with an optional `:port` (default 7777). A blank or badly written address or a port outside 1 to 65535 is refused with a message and nothing connects. While connecting it shows "Conectando…", the address cannot be edited and "Volver" has the focus. On failure it shows the reason's line, keeps the address and focuses "Conectar", or "Toc, toc" when nobody answered at a public address and there is no connection of before to come back to; "Volver" cancels a join under way and returns to the title.

After a failed join to a friend through a platform, the field SHALL show that friend's name, whole and selected, and "Conectar" SHALL try the same friend again; typing anything, or "Pegar", makes the field an address again. Whether the host that does not answer is the one this player was with SHALL be known by who hosts, or by the address and the address of the invitation, and never by the name shown.

Solo never shows this screen.

#### Scenario: Bad port
- **WHEN** the player enters "192.168.1.20:99999" and picks "Conectar"
- **THEN** the screen says the port is invalid and no connection starts

#### Scenario: A number missing
- **WHEN** the player enters "192.168.1" and picks "Conectar"
- **THEN** the screen says how an IP is written and no connection starts

#### Scenario: Nobody there
- **GIVEN** no host at the address
- **WHEN** the connection attempt fails
- **THEN** the screen says nobody answered, the address stays and the player can try again

#### Scenario: A name nobody knows
- **WHEN** the player enters a name the network does not know
- **THEN** the game keeps running while it is looked up, and the screen asks for the host's IP

#### Scenario: Volver cancels a join under way
- **GIVEN** a join still waiting on the backend
- **WHEN** the player picks "Volver"
- **THEN** the title shows, the game is offline, and no session starts later

#### Scenario: The same friend again
- **GIVEN** an invitation from Yuni that failed, and the join screen with "Yuni" in the field
- **WHEN** the player presses "Conectar"
- **THEN** the join goes to Yuni's party through the platform, and no computer named "Yuni" is looked up

#### Scenario: An address after a friend
- **GIVEN** the same screen
- **WHEN** the player types "192.168.1.20" and presses "Conectar"
- **THEN** the join goes to that address

#### Scenario: Two friends with one name
- **GIVEN** a player who lost the party of one friend called Yuni
- **WHEN** they try another friend called Yuni and nobody answers
- **THEN** the screen has the line of an invitation nobody answers, and not the one for the party they were in ("A host who has not opened yet")

#### Scenario: The way back after "Toc, toc"
- **GIVEN** a friend who came in by "Toc, toc" and was heard from another address than the invitation's
- **WHEN** the line is cut and they press "Conectar" with the invitation's address in the field
- **THEN** the join goes by the port the host still calls at

### Requirement: The last address
The join screen SHALL open from the title with the address this install tried last, kept with its settings and never sent anywhere. At a keyboard the field has the focus with the address selected; with a gamepad "Conectar" has it. A stored value that is not a well-formed address is dropped. The name of a friend tried through a platform SHALL never be stored there. Solo never opens that screen.

#### Scenario: The same friend tomorrow
- **GIVEN** a player who joined "192.168.1.20" yesterday
- **WHEN** they open "Unirse" and press Enter or A
- **THEN** the game connects to "192.168.1.20"

#### Scenario: After an invitation
- **GIVEN** a player whose last address is "192.168.1.20" and who then joins Yuni through a platform, twice
- **WHEN** they open "Unirse" from the title
- **THEN** the field holds "192.168.1.20"

### Requirement: The address to give a friend
While the party can be entered by address, a host's lobby SHALL name the one address a friend on the same network most likely needs ("Para unirse: 192.168.1.70"), with its port when it is not 7777 and a "Copiar" button that puts it on the clipboard as the join screen takes it. Up to two other addresses follow under it, those of virtual adapters last. With no network it says that nobody can join. With the address shut, which only happens in a copy with a platform, none of it shows, nor the advice about Windows after a while alone; that count begins when the address opens. Solo never shows the lobby.

#### Scenario: A virtual adapter
- **GIVEN** a computer with a Wi-Fi address 192.168.1.70 and a virtual machine's 172.20.0.1
- **WHEN** its player hosts
- **THEN** the lobby says "Para unirse: 192.168.1.70" and lists the other below

#### Scenario: Another port
- **GIVEN** a host that opened port 7780
- **WHEN** the lobby shows
- **THEN** the address reads "192.168.1.70:7780", and "Copiar" copies exactly that

#### Scenario: A host alone with no network
- **GIVEN** exactly 1 player hosting on a computer with no network
- **WHEN** the lobby shows
- **THEN** it says nobody can join, and "Empezar viaje" still starts the run

#### Scenario: Alone with the address shut
- **GIVEN** exactly 1 player hosting in a copy with a platform, the address shut
- **WHEN** a minute passes with nobody else aboard
- **THEN** no address shows and nothing about Windows is said

### Requirement: Inviting from the lobby
While the party can be entered by address, the host's lobby SHALL offer "Copiar invitación" beside its likeliest address, say that its addresses work in the same house and that Windows may ask about the network, and offer "Desde otra casa" ("Inviting from another house"). In a copy with a platform that last button reads "Invitar", and "Desde otra casa" is one press further on ("The ways in, on the host's screens").

#### Scenario: The lobby's own invitation
- **GIVEN** a host whose likeliest address is 192.168.1.70 on port 7777
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds the game's version, how to join and that address

#### Scenario: Exactly 1 player hosting, in a copy with a platform
- **GIVEN** exactly 1 player hosting there with the address open
- **WHEN** they press "Invitar" and then "Desde otra casa"
- **THEN** the window about other houses opens as in every copy, and "Volver" leads back to the page of the ways

### Requirement: Inviting from another house
"Desde otra casa" in the host's lobby and "Invitar" in the host's run menu SHALL open a window with the steps for a friend in another house: the public address to look up and write, the invitation to send, and the friend's "Toc, toc" to paste. In a copy with a platform both lead first to the page of the ways, whose "Desde otra casa" opens this window, and only while the way in by address is open. For whoever would rather open the port by hand it also names the router's usual page, the UDP port the host opened and this computer's address, unless the router has opened it or the window is saying what to do with Windows. "Copiar invitación" copies a message with the version, how to join and that address, and keeps the address on this computer for next time. Solo and clients never see it.

#### Scenario: The invitation is copied
- **GIVEN** a host on UDP port 7780 who wrote a public address with no port
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds that address with port 7780, and the window says to send it

#### Scenario: An address that cannot work from outside
- **WHEN** the host writes 192.168.1.70, or one that is badly written
- **THEN** the window says why and nothing is copied

#### Scenario: A run already going
- **GIVEN** exactly 1 player hosting, in a run
- **WHEN** they open the run menu
- **THEN** "Invitar" is there and opens the same window, while a solo run's menu has no "Invitar"

#### Scenario: Never a port nobody opened
- **GIVEN** a copy with a platform and the address shut
- **WHEN** the host looks for this window in the lobby and in the run
- **THEN** there is no button that leads to it, and nothing names port 7777 nor asks the router
