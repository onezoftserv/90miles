## ADDED Requirements

### Requirement: The host hears who could not come in
On a host, NetManager SHALL emit `turned_away(reason, who)` when a copy whose version or content differs knocks (`who` is its version, at most 16 characters) and when a player is refused because the party is full (`who` is their cleaned name). Nothing more is sent over the network for it.

#### Scenario: An older copy
- **GIVEN** one player hosting version 0.1.900
- **WHEN** a copy of version 0.1.850 connects
- **THEN** `turned_away` carries VERSION_DIFFERS and "0.1.850", and the copy joins nothing

### Requirement: An address typed with commas
`NetPeers.read_address` SHALL read a text made only of digits, dots, commas, colons and semicolons with its commas as dots and its semicolons as colons. Any other text is read as typed.

#### Scenario: A Spanish number pad
- **WHEN** a player types "192,168,1,20:7780"
- **THEN** the game joins 192.168.1.20 on port 7780
