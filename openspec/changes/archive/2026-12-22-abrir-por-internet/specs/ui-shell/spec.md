## ADDED Requirements

### Requirement: Opening the game to the internet
The host's window for a friend in another house SHALL offer "Abrir por internet", which asks the router to let the game's port in. Nothing is asked before that press. While the router answers the button waits and the window says so. Once open, the public address is written in its place, with its port where the router gave another, the steps by hand go away, "Copiar invitación" has the focus and the button reads "Cerrar por internet". When the router does not answer or says no, the window says which and keeps the steps by hand. When the router has no public address, it says that a friend should host. A platform whose friends need no port has no button, and solo and clients never see it.

#### Scenario: One press, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting on UDP port 7780, with a router that says yes
- **WHEN** they press "Abrir por internet" and then "Copiar invitación"
- **THEN** the message copied holds the router's public address and port 7780

#### Scenario: Only looking
- **WHEN** the host opens the window and closes it again
- **THEN** the router was asked nothing

#### Scenario: A router with it turned off
- **WHEN** no router answers
- **THEN** the window says it may have UPnP turned off and shows the steps by hand
