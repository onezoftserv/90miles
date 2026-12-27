## MODIFIED Requirements

### Requirement: Raft site and raft
The raft build site SHALL show its stage: until half its work, a rope round four stakes with the raft drawn in the sand inside it, a place for each thing it asks for (two tubes, six boards, three ropes), and in those places as many of each thing as have been put in, no more and no fewer (a party's raft asks for more: its first places hold two, one on top of the other, each filled before the next is begun, so an empty place always says that something is missing), wobbling with the work like the rest of the site, each in the colours it has in the hand (a rope is brown there and here); then a half-built frame; once built, the raft replaces it. The raft SHALL be one 96×64 sprite set, a home-made balsa of inner tubes, drums, planks and a door under two poles, used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck is gone from the crossing at once and what is drawn is the raft going down ("A broken vessel goes down in stages"). On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none; the structure itself, its interaction and the crossing deck do not move. On a crossing the deck's picture rides the sea ("The vessel rides the sea"); the deck itself stays on its rect. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Solo, what is still missing
- **GIVEN** exactly one player offline who has put one tube, four boards and one rope in the site
- **WHEN** they come back to it
- **THEN** they see one tube, four boards and one coil of rope in it, and the places of the other tube, two boards and two ropes scratched in the sand

#### Scenario: Two players, six boards are not all
- **GIVEN** a party of two, whose raft asks for eight boards and four ropes, with six boards, two tubes and three ropes in the site
- **WHEN** either of them looks at it
- **THEN** the places of two boards and one rope are still empty, and they fill with the last of each

#### Scenario: Damage states
- **GIVEN** a raft on the crossing at integrity 100
- **WHEN** it drops to 60, to 30 and to 0
- **THEN** the deck shows worn, then breaking, and then no deck, because it sank, its two halves going under where it was

#### Scenario: The hull rests on the sand
- **GIVEN** the sandbar and the coast cay built for one offline player, each with a built raft at its site
- **WHEN** the raft's look is drawn
- **THEN** its frame is moved toward the land beside the site by the art data's offset, the opaque pixels of its bottom rows lie over land cells, and the structure's own position is unchanged

#### Scenario: The shadow follows the stage
- **GIVEN** a solo player's raft site
- **WHEN** it is marked, holds materials, is half built and is built
- **THEN** it has no shadow while marked or holding materials, and the wide shadow under the hull once half built and once it is the raft

#### Scenario: The crossing deck does not move
- **GIVEN** a solo raft crossing
- **WHEN** the deck is drawn
- **THEN** its node stands on the crossing's deck rect exactly as before, with no beach offset, and its picture is moved from there only by the ride's step
