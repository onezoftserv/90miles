## ADDED Requirements

### Requirement: Toc, toc
When nobody answers at a public address, the join screen SHALL offer "Toc, toc". It opens a window that says what it does, and asks nothing before a press. That press has the friend's router asked, and the friend writes their public address unless the router told it. "Copiar toc, toc" copies a message for the host and the window waits, saying what is missing and that the message serves for ten minutes, until the friend is in, the wait ends or they press "Volver", which closes the port again. In the window about other houses, for the host in the lobby or in a run, "Pegar toc, toc" takes that message out of whatever was copied, and so does the field where the public address is written, which keeps the address it had. The window then says that the friend's house is being called, and then that they are in, or why the game would not have them. A text that is no "Toc, toc" is said to be so, an invitation pasted there and a "Toc, toc" pasted on the join screen are each said to belong in the other window, and when a friend has the host's own public address the host is told what a friend in the same house types, or which invitation to send them where this computer's address at home is not known. A public address, a text or a focus the player has gone on to is not taken from them when the router answers. Solo never sees any of it.

#### Scenario: The whole way, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting and a friend who got no answer at the host's public address
- **WHEN** the friend copies their "Toc, toc" and the host pastes it
- **THEN** the friend's window gives way to the lobby and the host's window says they are in

#### Scenario: Not what was asked for
- **WHEN** the host pastes their own invitation, or any other text
- **THEN** the window says what it is, and nobody is called

#### Scenario: Pasted where the address goes
- **GIVEN** a host with their public address written
- **WHEN** they paste the friend's whole message into that field
- **THEN** the friend's house is called and the field still holds the host's address

#### Scenario: The same message, after leaving
- **GIVEN** a friend who came in this way and is gone
- **WHEN** the host pastes the same message again
- **THEN** the friend's house is called again, and the window does not say they are in

#### Scenario: In as far as the game
- **GIVEN** a friend with another version of the game
- **WHEN** the two houses meet
- **THEN** the host's window says that somebody with another version wanted to come in, and which

#### Scenario: Giving up
- **GIVEN** a friend waiting
- **WHEN** they press "Volver"
- **THEN** the port in their router is closed and the join screen is as before

## MODIFIED Requirements

### Requirement: Join screen
The join screen SHALL take a host's IP or name with an optional `:port` (default 7777). A blank or badly written address or a port outside 1 to 65535 is refused with a message and nothing connects. While connecting it shows "Conectando…", the address cannot be edited and "Volver" has the focus. On failure it shows the reason's line, keeps the address and focuses "Conectar", or "Toc, toc" when nobody answered at a public address and there is no connection of before to come back to; "Volver" cancels a join under way and returns to the title. Solo never shows this screen.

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

### Requirement: Pasting an invitation
The join screen SHALL take the whole message the host sent and leave only its address in the field. The word that holds the host's house, when the message has one, is kept with this computer's settings beside that address, for "Toc, toc" and for coming back. "Pegar" reads what was copied, only when pressed, and leaves the focus on "Conectar"; with no address in it, the screen says so and keeps what was there.

#### Scenario: The invitation pasted whole
- **GIVEN** the host's invitation copied from a chat
- **WHEN** the player picks "Pegar"
- **THEN** the field shows only the host's address and port, and one press on "Conectar" tries it

### Requirement: Opening the game to the internet
The host's window for a friend in another house SHALL offer "Abrir por internet", which asks the router to let the game's port in. Nothing is asked before that press. While the router answers the button waits and the window says so. Once open, the public address is written in its place, with its port where the router gave another, the steps by hand go away, "Copiar invitación" has the focus and the button reads "Cerrar por internet". When the router does not answer or says no, the window says which and keeps the steps. When the router has no public address, it says that this router is behind another one, which may be the company's box or one that several homes share, and keeps the steps. What the host has written or gone on to in the meantime stays when the router says no, and the address a router tells while it opens nothing is written only where the field is as it was. On Windows, when the firewall holds a rule that shuts this copy of the game out, the window says so whatever the router said, with a button that opens the page where it is changed; when that cannot be read it says nothing about it. A platform whose friends need no port has no button, and solo and clients never see it.

#### Scenario: One press, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting on UDP port 7780, with a router that says yes
- **WHEN** they press "Abrir por internet" and then "Copiar invitación"
- **THEN** the message copied holds the router's public address and port 7780

#### Scenario: Only looking
- **WHEN** the host opens the window and closes it again
- **THEN** the router was asked nothing

#### Scenario: A router with it turned off
- **WHEN** no router answers
- **THEN** the window says it may have UPnP turned off and shows the steps

#### Scenario: A router behind another
- **GIVEN** a router whose own address is 192.168.0.10
- **WHEN** the host presses "Abrir por internet"
- **THEN** the window says that this router is behind another one, and does not say that the company shares an address

#### Scenario: Windows said no
- **GIVEN** a firewall rule of Windows that blocks this copy of the game
- **WHEN** the router says yes
- **THEN** the window says that Windows does not let the game through and offers the page that changes it

### Requirement: Inviting from another house
"Desde otra casa" in the host's lobby and "Invitar" in the host's run menu SHALL open a window with the steps for a friend in another house: the public address to look up and write, the invitation to send, and the friend's "Toc, toc" to paste. For whoever would rather open the port by hand it also names the router's usual page, the UDP port the host opened and this computer's address, unless the router has opened it or the window is saying what to do with Windows. "Copiar invitación" copies a message with the version, how to join and that address, and keeps the address on this computer for next time. Solo and clients never see it.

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
