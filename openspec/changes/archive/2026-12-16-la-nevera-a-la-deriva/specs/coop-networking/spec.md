## ADDED Requirements

### Requirement: The floating cooler on every peer
The floating cooler's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll, and every peer SHALL find the same cell for it from the built island with nothing sent. Its two reef sharks are the host's creatures and reach the clients as every island creature does. A client's grab is its own body's interaction, held on the host; the host decides it with the client's body and inventory as the host has them, hands the closed cooler to the client's inventory (which reaches the client as its inventory does), sets the run flag and tells every client that the cooler was taken, and every peer stops drawing it and offering it. A refusal is read by the player who held. The first-sight line is each peer's own player's, with nothing sent. A player who joins or comes back to the island SHALL receive whether the cooler still floats after the world state that loads its island, and read no line for it until they come within sight. Solo: nothing is sent.

#### Scenario: A client grabs it
- **GIVEN** a host on land and a client swimming beside the floating cooler, the client with free strip slots
- **WHEN** the client holds interact 1 s on it
- **THEN** the client's strip holds the closed cooler with its contents, the run flag is set on the host, and the cooler no longer floats on either peer

#### Scenario: The same cell on both
- **GIVEN** a host and a client on an island where the cooler's roll holds
- **WHEN** both have furnished the island
- **THEN** both draw it on the same cell

#### Scenario: A joiner after the grab
- **GIVEN** a host who took the cooler on their island
- **WHEN** a client joins
- **THEN** no cooler floats on the client's island and nothing offers its grab
