## ADDED Requirements

### Requirement: The patrol that stops on every peer
The anchored boat's keeper SHALL stand at the same path in every peer's session on an island where the piece stands. When the boat anchors, the host SHALL send every client in the run the anchor point, the stern point, the crew's circles (radius, start angle and direction each) and the island-clock second the swim began; each peer SHALL place the swimmers from that and the shared island clock, with nothing more sent while they swim, and SHALL draw them only while the boat's synced state is `ANCHORED`. A joiner SHALL receive the anchor while the boat still holds it, and whether it was robbed, with its join state and no line. Only the host sees, takes and decides: a client's hold at the stern is completed on the host, which gives the items into that player's bag (synced as every bag) and tells every peer the stern is robbed; a refusal is told to the holder only. The lines reach every player on the island. Solo has no client: nothing is sent.

#### Scenario: Both see the crew
- **GIVEN** a host and a client on an island where the boat anchors
- **WHEN** it anchors
- **THEN** both peers place each swimmer at the same point at the same clock second and both read the anchor line

#### Scenario: A client robs it
- **GIVEN** a host and a client, the client's player at the surface by the stern, unseen
- **WHEN** the client's hold completes
- **THEN** the flare and the life vest are in the client's bag on both peers and neither peer offers the stern again

#### Scenario: A joiner finds it anchored
- **GIVEN** a host whose boat is anchored and was robbed
- **WHEN** a client joins and its island loads
- **THEN** the client draws the crew in the water and offers no theft
