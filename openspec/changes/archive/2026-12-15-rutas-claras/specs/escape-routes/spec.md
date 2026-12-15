## MODIFIED Requirements

### Requirement: Tended carriers
A SIGHTING route whose carrier needs care (`RouteData.free_hold_s` above 0, or a `feed_item_id` with a `feed_count`) SHALL carry nobody until it is freed and fed. Using the carrier SHALL first free it after holding interact for `free_hold_s` (a tool in hand whose verb fits `free_tool_kind` shortens the hold), then take one `feed_item_id` from the user's own inventory per use until `feed_count` are fed, and only then ask the host to start the route. Every player SHALL be offered the carrier's prompt at every stage; a hold with nothing the step under way takes in hand SHALL take nothing and SHALL tell that player what it takes. The care SHALL be the host's, and every client, a joiner included, SHALL hear it through the island's routes node. When the route starts, the carrier SHALL be gone for every peer. A SIGHTING route with no discover conditions SHALL be discovered by a player within its reveal radius of the carrier. Solo alternative: none needed; one player frees, feeds and rides alone.

#### Scenario: Hungry, she carries nobody
- **GIVEN** exactly one offline player beside a freed Vieja who has eaten two fish
- **WHEN** the player asks to start the turtle route
- **THEN** it is refused, and it starts after the third fish

#### Scenario: The care reaches a joiner
- **GIVEN** a host that freed Vieja and fed her two fish
- **WHEN** a client joins
- **THEN** the client's Vieja is freed with two fish fed

#### Scenario: Empty hands
- **GIVEN** exactly one offline player with no fish beside a freed Vieja
- **WHEN** they hold interact on her
- **THEN** she eats nothing and the notice row reads "Te falta: pescado crudo."

## ADDED Requirements

### Requirement: A refused route says why
When the host refuses to start a route for a player, it SHALL tell that player the first reason, in this order: an item that starts a route the island does not offer; a route started by an item that is not found yet (its first failing discover condition); the first failing requirement; a launch the patrol sees; for a swimmers' route, the sender's first failing rider rule; a carrier that did not stop, or was already asked in this in-game hour. The reason SHALL travel as a key, an id and a number, and the player's HUD SHALL show it on the notice row in its own language with the refusal sound. A refused raft under its lashings line SHALL send nothing: its launch prompt says so. Solo alternative: none needed; the lone player is the host and hears its own refusals.

#### Scenario: Too tired for the pod
- **GIVEN** exactly one offline player with 70 energy beside the dolphins at dawn
- **WHEN** they hold interact on the pod
- **THEN** nobody leaves and the notice row reads "Te falta energía: hace falta 75."

#### Scenario: The boat sails past
- **GIVEN** exactly one offline player by a lit fire at the fishing boat's hour, in a run whose boat does not stop this hour
- **WHEN** they signal it, and then again
- **THEN** the row reads "El barco siguió de largo.", then "Ya siguió de largo. Prueba en otra hora."

#### Scenario: No fire, no boat
- **GIVEN** exactly one offline player at the boat's hour with no fire beside them
- **WHEN** they signal it
- **THEN** the row reads "Sin candela al lado no te ven."

### Requirement: A found route's hint
When the host finds a route on an island, every peer still on the island SHALL show on its notice row the hint of the island chain's row for that route (a handmade island: the first chain row, by chain id, that names the route with a hint), in pages of at most two rows of 50 glyphs, 6 s each. A route SHALL be told once per island. A route with no hint SHALL show nothing.

#### Scenario: The pod at dawn
- **GIVEN** exactly one offline player on an island offering the dolphins
- **WHEN** they find the pod at dawn
- **THEN** the notice row shows "Al amanecer, si 'tá claro, los delfines pasan por la orilla de la balsa."
