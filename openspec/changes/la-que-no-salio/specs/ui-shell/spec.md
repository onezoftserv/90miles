## ADDED Requirements

### Requirement: A red rag inland
While the thing somebody left far inland stands with nothing taken from it, out of the view, and this peer's player has not yet been within `seen_tiles` (9) of it with it in view, the player's HUD SHALL show a red rag waving on a pole at the view's edge, where the line from the view's centre to it leaves the band the smoke keeps to, in a small window with an arrow beside it that points the way, as the smoke's. Once an island, `line_delay_s` (9 s) after it stands and never over something the player is saying, the player SHALL say which way it lies from where they are ("Allá pa'l norte hay un trapo rojo en un palo. Alguien dejó algo."), in a bubble only that peer sees. What hides the smoke inland hides the rag: a screen, fog, a squall, a player at sea, held or taken. It SHALL never cover a HUD window, an arrow or the smoke. Each peer draws its own; nothing is sent and the simulation never changes.

#### Scenario: Solo, on landing
- **GIVEN** one offline player landing on island 3 with the suitcase 50 tiles north
- **WHEN** 9 s pass and they are saying nothing
- **THEN** a red rag waves at the top edge of the view and they say it is to the north

#### Scenario: Solo, seen and left
- **GIVEN** that player
- **WHEN** they walk up to it, take nothing and go back to the raft
- **THEN** the rag does not come back

#### Scenario: Two players
- **GIVEN** a host and a client, both far from it
- **WHEN** the host's player takes something from it
- **THEN** the rag goes on both screens
