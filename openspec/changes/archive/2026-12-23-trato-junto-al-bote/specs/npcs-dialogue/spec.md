## MODIFIED Requirements

### Requirement: A skipper talks at his moored boat
An NPC standing beside the carrier of a route he carries on that island SHALL talk from states named after the route: `<route>_greet` on a player's first talk with him there, `<route>_ready` while the talker meets the route's requirements, `<route>_chat` otherwise. Who met him at the boat SHALL be kept apart from his ordinary talk, and SHALL count as having met him, on that island, for his trade and for the choices his lines offer. When his boat sails he SHALL leave the island with it, on every peer. Solo alternative: none needed.

#### Scenario: Ramón at the cove, then on the reef
- **GIVEN** exactly one offline player who talked to Ramón at his boat in the cove and then rode it
- **WHEN** they talk to him by his traps on the first reef
- **THEN** he greets them by the trip and offers the trap favour, as at a first meeting

#### Scenario: He says when the price is in hand
- **GIVEN** a player who met Ramón at his boat
- **WHEN** they talk to him again carrying three nails
- **THEN** he says his ready line instead of his chat: by day to wait for the dark, at night to climb aboard

#### Scenario: Solo buys his rope at the cove
- **GIVEN** exactly one offline player who has only talked to Ramón by his boat and holds what the rope costs
- **WHEN** they pick the rope in his trade panel
- **THEN** the rope is theirs and he answers with his `trade_ok` line
