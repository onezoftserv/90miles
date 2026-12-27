## MODIFIED Requirements

### Requirement: Coast cay contents
The coast cay's standard face (the bunker) SHALL hold the observation post on the rocky point (4 nails, 1 mirror; a dead radio and two wall slogans as signs; the only shade), the lagoon, 4 aloe on a dune, a rope cache on the north dune (4 rope, 1 lighter, a crossed-stick sign), a flotsam line (2 inner tubes, 2 plastic jugs), 8 driftwood, 2 dry grass on the dune beside the workbench, 5 palms with 10 coconuts and the raft build site. This changes the counts in `docs/ISLANDS.md` §2, which listed no dry grass. Flotsam and driftwood return after a squall; the dry grass does not. Counts are fixed, not scaled by party size. Under the post's second slogan a scratched note SHALL warn of the coast guard cutter that waits on the crossing out of the coast, and name a rider's two answers to its light: tie down flat on the raft, or paddle out of it, words that hold by day too (la-garita). The line fits the sign note in both languages. The fishing village (`caserio`) keeps all of these but the post and holds its own instead. Exactly 1 player finds the same counts.

#### Scenario: The coast cay loads
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it has 5 palms holding 10 coconuts, its pick-ups are 4 nails and 1 mirror at the post, 4 aloe on the dune, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood on the beach and 2 dry grass on the dune within 3 tiles of the workbench, it has 4 signs (the radio and two slogans at the post, and the crossed-stick sign), one lagoon drinking spot and one raft build site, and the post's cells are the only shaded cells

#### Scenario: Solo reads the warning at the post
- **GIVEN** one offline player on the coast cay, standing at the post's second slogan
- **WHEN** they press E
- **THEN** the sign note shows the slogan and, under it, the warning naming the guardacostas, tying down and paddling out of the light, within the note's eight lines
