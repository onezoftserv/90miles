## ADDED Requirements

### Requirement: The guard's dinghy on every peer
The patrol dinghy's keeper SHALL stand on every peer at the same path from the same roll (the run seed, the island's number and its family), with nothing sent. The host alone decides when the dinghy is left alone, when it is no longer offered and when it is stolen. The route's grant reaches each client with its carrier's cell, and a joiner before it hears who left by which route (escape-routes "A route granted by an effect"); the carrier's going reaches each client and each joiner as a tended carrier's does; the dinghy left alone reaches each client in the run by the keeper's own message, with where it lies, and each reads its own line; a joiner, or a player back after its join state, gets the keeper's state with no line. Every peer reads whether a soldier stands within the guard radius of the carrier from the soldiers' synced places, so the prompt and the host's check agree. A client's theft is its own hold on the carrier, sent as any interaction and decided on the host. The boat's `dinghy_stolen` is synced with its other squad fields, so every peer, a joiner too, stops drawing that dinghy. Anything about the keeper not from the host is ignored. Solo: nothing is sent.

#### Scenario: A client takes it
- **GIVEN** a host and a client on an island where the dinghy was left alone, the client's player beside its carrier and no soldier within 4 tiles
- **WHEN** the client's player holds on it
- **THEN** the host starts the route for the client's player, the client is in the crossing, and on both peers the carrier is gone and the boat's dinghy is no longer drawn

#### Scenario: Both read where it lies
- **GIVEN** a host and a client on the island, the client's player east of the dinghy and the host's player north of it
- **WHEN** the dinghy is left alone
- **THEN** the client's player reads that it lies to the west and the host's player that it lies to the south

#### Scenario: A joiner while it waits
- **GIVEN** a host whose dinghy was left alone and not yet taken
- **WHEN** a player joins
- **THEN** the joiner offers the route with its carrier at the same cell, reads no line, and can take it

#### Scenario: A soldier on the client's screen
- **GIVEN** a host and a client, the dinghy offered, a soldier walking to within 3 tiles of its carrier
- **WHEN** both peers read the carrier
- **THEN** neither offers its prompt until the soldier is more than 4 tiles off
