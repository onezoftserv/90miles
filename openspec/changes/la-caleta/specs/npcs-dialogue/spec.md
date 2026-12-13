# Spec Delta

## ADDED Requirements

### Requirement: A skipper talks at his moored boat
An NPC standing beside the carrier of a route he carries on that island SHALL talk from states named after the route: `<route>_greet` on a player's first talk with him there, `<route>_ready` while the talker meets the route's requirements, `<route>_chat` otherwise. Who met him at the boat SHALL be kept apart from his ordinary talk. When his boat sails he SHALL leave the island with it, on every peer. Solo alternative: none needed.

#### Scenario: Ramón at the cove, then on the reef
- **GIVEN** exactly one offline player who talked to Ramón at his boat in the cove and then rode it
- **WHEN** they talk to him by his traps on the first reef
- **THEN** he greets them by the trip and offers the trap favour, as at a first meeting

#### Scenario: He says when the price is in hand
- **GIVEN** a player who met Ramón at his boat
- **WHEN** they talk to him again carrying three nails
- **THEN** he says his ready line instead of his chat: by day to wait for the dark, at night to climb aboard

### Requirement: An NPC rule may name a handmade island
An NPC's spawn rule SHALL be able to name handmade islands (`layout_ids`) beside chains (`chain_ids`); the rule holds on an island either list names, and on any island when both are empty. The content check SHALL refuse a name that is not an island.

#### Scenario: Ramón's cove rule
- **GIVEN** Ramón's rule that names the coast cay, island 2 and La Esperanza II
- **WHEN** the coast cay is island 2 and offers the boat
- **THEN** the rule holds there, and on no reef and no other island
