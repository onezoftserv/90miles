# Spec Delta

## ADDED Requirements

### Requirement: Handmade islands dressed from the run seed
A handmade layout with `parajes` rules (the sandbar and the coast cay) SHALL be dressed for each run from (run seed, island index, layout id): 3 or 4 parajes are laid on its emptiest ground, so every run starts on a different sandbar and reaches a different coast cay, and every peer dresses the same island. A zone's spot SHALL be land reached on foot from the solo spawn, at least `empty_tiles` (10) steps from anything standing, at least `apart_tiles` (12) tiles from the parajes already laid and 3 from the grid edge; the paraje for it is drawn by weight among those whose site, ground and distance to water suit. Every draw SHALL be an integer draw from SHA-256 seeded streams (`IslandSeeds`), never `hash()` or `randf`. The dressed layout is a new layout; the drawn one is never changed. With exactly 1 player, offline, dressing needs no teammate and no network.

#### Scenario: Two runs, two sandbars
- **GIVEN** two solo runs, offline, with run seeds 21 and 22
- **WHEN** each run's first island is built
- **THEN** both are the sandbar, their rows differ, and each holds 3 or 4 parajes

#### Scenario: The same seed dresses the same island
- **GIVEN** run seed 5
- **WHEN** the sandbar is dressed twice offline, and once more on a worker thread
- **THEN** the three have the same rows, the same legend and the same island hash

#### Scenario: The empty ground is filled
- **GIVEN** the sandbar and the coast cay dressed for 20 run seeds
- **WHEN** the share of land reached on foot farther than 10 steps from anything standing is measured
- **THEN** it is under 25% on every island and under 55% of the share on the island as drawn

### Requirement: Parajes as data
A paraje SHALL be a `ParajeData` file in `game/resources/parajes/`: the layouts it may dress, its weight, how far from the shore its site lies and on what ground, an optional coast change (a point grown into the sea or a cove bitten into the shore), a ground patch, a landmark look, marks, a trail to the water, a roof's shade, tide pools, a sign in Spanish first with its English, its loot (each with a chance, a count and how near the site) and its creatures. Adding a paraje SHALL need only a data file. Six ship: the raft for sale, the stranded boat, the camp of the ones who left, the dogtooth rock, the thicket and the rookery (coast cay only).

#### Scenario: Each paraje lays what it names
- **GIVEN** the sandbar and the coast cay dressed over 60 run seeds
- **WHEN** the parajes laid are read
- **THEN** every paraje kind is laid at least once, and each laid paraje stands its landmark look at its site

#### Scenario: The thicket's hutía
- **GIVEN** a dressed island holding the thicket with its hutía
- **WHEN** the island is built
- **THEN** the hutía's creature post is on scrub ground

### Requirement: The island's own places stay as drawn
Dressing SHALL keep every glyph of the drawn layout that is not bare ground on its cell, and SHALL never repaint, carve or build on the ground within `keep_tiles` (5) of one. Every piece a paraje lays, and every place drawn that was reached on foot, SHALL stay reachable on foot from the solo spawn; a paraje that would cut one off is put back whole and the next is tried. New land SHALL have a ring of shallows. A roof's shade is never laid on rock.

#### Scenario: A lone player's sandbar keeps its places
- **GIVEN** the sandbar dressed for a 1-player run, offline
- **WHEN** it is compared with the sandbar as drawn
- **THEN** every palm, pick-up, sign, spawn, tide pool, shaded hut cell, raft site and decor of the drawn sandbar is on the same cell, and everything on the dressed sandbar is reached on foot from the solo spawn

### Requirement: Seed 0 keeps the island as drawn
A run seed of 0 SHALL give the handmade island as drawn, with no island hash, for tests and the dev scenes. The shell SHALL never roll 0.

#### Scenario: A solo run with seed 0
- **GIVEN** a shell whose seed source returns 0
- **WHEN** the one player starts a solo run
- **THEN** the island is the sandbar as drawn and its island hash is empty

### Requirement: The run's first island is dressed before it is built
The shell SHALL roll the run seed before it builds the first island, and the host (or solo) builds island 1 dressed from it; island 2 is dressed on a worker thread while the party is on island 1, as the reefs are prepared. "Otra vez" rolls a new seed, so it starts on another sandbar.

#### Scenario: Otra vez starts on another sandbar
- **GIVEN** a solo run on run seed 21 that ends
- **WHEN** the player picks "Otra vez" and the new run rolls seed 22
- **THEN** the new run's sandbar has other rows than the first run's

### Requirement: Creatures stood by a layout
A layout MAY name glyphs that stand a creature at their cell (`creature_glyphs`); the host SHALL spawn them with the island's other creature posts, and rolled creatures and raids SHALL keep clear of their cells.

#### Scenario: A solo player meets the thicket's hutía
- **GIVEN** a 1-player run, offline, on a sandbar dressed with the thicket and its hutía
- **WHEN** the island's creatures are placed
- **THEN** a hutía stands on its post cell

### Requirement: The shelter art stays on the hut
A layout MAY name the shade glyphs its shelter art stands over (`IslandLayout.shelter_cells`); a dressed layout names its base's, so a paraje's roof never moves the hut's or the post's shelter art. A paraje's roof shade is still a roof to rest under.

#### Scenario: The hut stays on the sandbar's hut
- **GIVEN** a solo run on a sandbar dressed with the camp of the ones who left
- **WHEN** the island is built
- **THEN** its shelter cells are the drawn hut's 12 shaded cells and the lean-to stands on their back edge

### Requirement: Dressed islands between peers
A dressed island's hash SHALL be the SHA-256 of its canonical text (`ParajeText`), carried by the host's travel message and the world state as a reef's is. A client builds its first island before the world state names the run seed, so it builds the island as drawn and then rebuilds the host's dressed island as soon as the host's hash differs from its own island's; the host's pick-ups and creatures are untouched by the rebuild. A client whose own dressing differs from the host's asks the host once and builds the host's text, which SHALL fit the session's limit (64 KiB). The parser SHALL refuse a text whose base is not a dressable layout, whose rows are over 128 cells or uneven, that uses a space, quote or backslash as a glyph, that holds an unknown line, or whose island reads with problems. One player needs none of this: offline, the dressed island is built at once.

#### Scenario: Host and client start on the same dressed sandbar
- **GIVEN** a host with run seed 7 and a client in the lobby
- **WHEN** the host begins the run, and later travels to the coast cay
- **THEN** both peers end on the sandbar dressed for run seed 7 with the host's island hash, and then on the coast cay dressed for run seed 7 with the host's island hash

#### Scenario: The dressed text travels
- **GIVEN** the sandbar and the coast cay dressed for 20 run seeds
- **WHEN** each is written as text and read back
- **THEN** each text is under 65,536 bytes and reads back to an island with the same hash

#### Scenario: A bad text is refused
- **GIVEN** a dressed text whose base names the reef or a layout with no parajes rules, or whose rows are uneven, or that holds an unknown line
- **WHEN** a client reads it
- **THEN** no island is built from it

## MODIFIED Requirements

### Requirement: Travelling to a generated island
A layout's next island SHALL be able to name a chain template; island travel then generates it from the run seed, the next island index and that chain on every peer and lands the riders as on a handmade island. The host's travel message carries the island id, its index (1–8) and, for a chain or a handmade island dressed from the run seed, the island hash; any other message is ignored. A handmade layout with `parajes` rules is accepted with an empty hash (seed 0, as drawn) or a well-formed one; any other handmade layout only with an empty hash. The world state tells joiners the same three. With exactly 1 player, offline, the crossing's end loads it at once.

#### Scenario: A solo crossing lands on a generated reef
- **GIVEN** a 1-player run, offline, on a test copy of the coast cay whose next island names `reef_traps`, with run seed 1
- **WHEN** the player's raft crossing ends with the raft at integrity 70
- **THEN** the island is island 3 of `reef_traps` for run seed 1, the player stands on its first landing cell, a raft with integrity 70 stands at its raft build site, and the run has not ended

#### Scenario: Host and client land on the same reef
- **GIVEN** a host and a client on a test copy of the coast cay whose next island names `reef_traps`
- **WHEN** the host travels
- **THEN** both peers build island 3 of `reef_traps` with the same island hash, both players stand on its landing cells, and the client sees the host's pick-ups

#### Scenario: A bad travel message is ignored
- **GIVEN** a client in a hosted run
- **WHEN** a travel message arrives from the client itself, or names an unknown id, or carries index 9 or a hash that is not 64 hex characters, or carries a hash for a handmade layout with no `parajes` rules
- **THEN** no island is loaded on any peer
