## ADDED Requirements

### Requirement: Toc, toc
When nobody answers at a public address, the join screen SHALL offer "Toc, toc". It opens a window that says what it does, and asks nothing before a press. That press has the friend's router asked, and the friend writes their public address unless the router told it. "Copiar toc, toc" copies a message for the host and the window waits, saying what is missing, until the friend is in, the wait ends or they press "Volver", which closes the port again. In the window about other houses, for the host in the lobby or in a run, "Pegar toc, toc" takes that message out of whatever was copied and says that the friend's house is being called, and then that they are in, or why the game would not have them. A text that is no "Toc, toc" is said to be so, an invitation pasted there and a "Toc, toc" pasted on the join screen are each said to belong in the other window, and when a friend has the host's own public address the host is told to send them the invitation for the same house. A public address, a text or a focus the player has gone on to is not taken from them when the router answers. Solo never sees any of it.

#### Scenario: The whole way, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting and a friend who got no answer at the host's public address
- **WHEN** the friend copies their "Toc, toc" and the host pastes it
- **THEN** the friend's window gives way to the lobby and the host's window says they are in

#### Scenario: Not what was asked for
- **WHEN** the host pastes their own invitation, or any other text
- **THEN** the window says what it is, and nobody is called

#### Scenario: In as far as the game
- **GIVEN** a friend with another version of the game
- **WHEN** the two houses meet
- **THEN** the host's window says that somebody with another version wanted to come in, and which

#### Scenario: Giving up
- **GIVEN** a friend waiting
- **WHEN** they press "Volver"
- **THEN** the port in their router is closed and the join screen is as before

## MODIFIED Requirements

### Requirement: Opening the game to the internet
The host's window for a friend in another house SHALL offer "Abrir por internet", which asks the router to let the game's port in. Nothing is asked before that press. While the router answers the button waits and the window says so. Once open, the public address is written in its place, with its port where the router gave another, the steps by hand go away, "Copiar invitación" has the focus and the button reads "Cerrar por internet". When the router does not answer or says no, the window says which and keeps the steps. When the router has no public address, it says that this router is behind another one, which may be the company's box or one that several homes share, and keeps the steps. On Windows, when the firewall holds a rule that shuts this copy of the game out, the window says so whatever the router said, with a button that opens the page where it is changed; when that cannot be read it says nothing about it. A platform whose friends need no port has no button, and solo and clients never see it.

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
