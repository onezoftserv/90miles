## MODIFIED Requirements

### Requirement: Ramón remembers the trip
When a carrier that the island's row names (Ramón for the sandbar's boat) takes riders, the host SHALL set the run flag `rode_with_<npc id>` (`rode_with_ramon`). A carrier that goes past SHALL set nothing. On the first reef, Ramón's first talk to a player SHALL open with the trip when the flag is set, then ask about the blue raft as his plain greeting does, then offer his favour; without the flag he greets them as he otherwise would (npcs-dialogue "Ramón remembers where you met"). Solo alternative: none needed; the lone rider is remembered.

#### Scenario: Solo, remembered on the first reef
- **GIVEN** exactly one offline player who rode Ramón's boat off the sandbar
- **WHEN** they reach the first reef and talk to Ramón for the first time
- **THEN** he says "¡Mira quién llegó! La Esperanza flotó, pa' que conste…", then that half the traps are his, then asks about the blue raft and expects no answer, then offers his favour

#### Scenario: A boat that went past
- **GIVEN** exactly one offline player whose hail the boat went past
- **WHEN** the hail is answered
- **THEN** the run flag `rode_with_ramon` is not set

#### Scenario: A client is remembered by the host
- **GIVEN** a host and a client, and Ramón's boat that stops for the client
- **WHEN** the client boards
- **THEN** the host's run sets `rode_with_ramon`, and on the first reef the client who talks to Ramón hears the greeting that remembers the trip, chosen on the host and sent as line ids
