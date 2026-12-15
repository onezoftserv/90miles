## ADDED Requirements

### Requirement: A joiner sees no old work land
A peer SHALL land no tick for build progress made before it held that build's state. A client SHALL read a synced build or raft job's progress for its work tells only once the host's state for that site has reached it, and the first progress it reads SHALL only seed. The host and a solo player hold every site's state. This SHALL work the same with exactly one player, offline.

#### Scenario: A joiner whose view runs before the site's state
- **GIVEN** a host whose fire site is half built and nobody working it, and a client joining whose work tells already run
- **WHEN** the site's copy spawns on the client at 0 and the host's state then brings it to half
- **THEN** no tick lands, no chip flies and no tick is heard on the client, and once the host's player works the site again the client's copy ticks in wood
