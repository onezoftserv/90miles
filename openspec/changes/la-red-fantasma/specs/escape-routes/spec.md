# Spec Delta

## ADDED Requirements

### Requirement: Vieja waits at her ghost net
On a reef that offers the turtle and holds her ghost net (docs/ISLANDS.md, reef POIs), Vieja SHALL wait tangled on the water cell nearest the net's anchor, the same cell on every peer, placed before any carrier without a starter POI. Without the net she SHALL wait by the raft site as before. Freeing, feeding and riding her are unchanged. Solo alternative: none needed; one player frees her alone (8 s by hand, 3 s with a blade), feeds her three fish and rides her.

#### Scenario: A lone player finds her at the net and rides her
- **GIVEN** exactly one offline player on a generated reef that offers the turtle and holds her ghost net
- **WHEN** the player walks to the net, frees Vieja by holding interact for 8 s, gives her three raw fish and uses her
- **THEN** Vieja was beside the net's rock, the net was drawn there, and the player leaves the island on her back

#### Scenario: Every peer puts her at the same net
- **GIVEN** a host on a reef island with the turtle's ghost net, and a client that builds the island from the host's text
- **WHEN** both islands are furnished
- **THEN** Vieja is at the same water cell beside the net on both, and both draw the net on the same cell

#### Scenario: No net, by the raft as before
- **GIVEN** an island that offers the turtle with no start for her
- **WHEN** it is furnished
- **THEN** Vieja waits on the water cell nearest the raft site, as before this change
