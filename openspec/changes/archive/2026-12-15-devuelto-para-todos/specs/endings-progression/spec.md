## MODIFIED Requirements

### Requirement: Devuelto at sea
When the cutter rams the whole party on the final crossing, the capture router SHALL end the run as `devuelto` on every peer through the session's CaptureScene. La captura SHALL not play, the run SHALL count as a loss, and it SHALL count as a capture toward the Pluma de galleguito. A capture on the last island SHALL still play La captura. No peer SHALL land the party while the router's word is on its way: every peer SHALL read a rammed final crossing from the crossing's result, where every living rider is a captive, and SHALL keep the run open for `devuelto` when that leaves nobody in the run free. A ram that leaves a teammate free (one who already crossed, or one still on the island) is no whole-party capture.

#### Scenario: A lone balsero in the last beam
- **GIVEN** one offline player standing aboard during the cutter's last pass
- **WHEN** the cutter rams the raft
- **THEN** the run ends as `devuelto`, with no scene of La captura, and the profile counts a capture

#### Scenario: A client never lands a rammed party
- **GIVEN** a host and a client riding the final crossing, the client not yet told of its capture
- **WHEN** the cutter rams the raft and the crossing ends on both peers
- **THEN** the client keeps the run open and never lands, and the run ends as `devuelto` on both peers

#### Scenario: A teammate free on the far shore
- **GIVEN** a client who crossed first and waits, free, on the far shore of the last island
- **WHEN** the cutter rams the host's raft on the final crossing
- **THEN** no `devuelto` comes, and both peers land
