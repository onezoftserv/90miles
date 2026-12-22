# npcs-dialogue delta: cada-uno-en-su-lao

## ADDED Requirements

### Requirement: Camps keep apart
A spawn rule MAY keep its NPC a number of tiles from everybody else who stands on the island (`apart_tiles`). The host SHALL stand such NPCs after all the others, each on the free cell nearest its place that is at least that far from everyone already stood, or, where the island has none, on the nearest free cell. The other balseros and the crew with the motor SHALL keep 12 tiles, Garrido 3. Yoyo SHALL wait on the fourth island's reef. The same with exactly 1 player, offline.

#### Scenario: Solo meets both crews
- **GIVEN** one offline player on a reef where both crews camp
- **WHEN** the island's people are stood
- **THEN** the two talkers are 12 tiles apart or more, and neither is within 12 tiles of anybody else

#### Scenario: A small island still has its camp
- **GIVEN** an island with no free sand 12 tiles from its people
- **WHEN** a crew camps there
- **THEN** it stands on the free sand nearest its palm

## MODIFIED Requirements

### Requirement: The other balseros' camp
A standing NPC with a balseros file SHALL be a group: the one who talks, and one or two mates drawn from the file's looks, the number and the looks drawn from the run seed and the island. *Los otros balseros* (`otros_balseros`) SHALL camp from island 2 to island 5 on the islands where the set piece `balseros_camp` rolls (50%, its own dice, never at run seed 0), always on the coast cay's fishing village, on at most two islands a run and never on the last. They stand on the beach or the dune, as near a palm as keeping twelve tiles from everybody else allows, the mates within 4 tiles, beside a pile of what they have: 2 inner tubes, 2 coconuts and 2 driftwood. The first time they see a visible player within 8 tiles they call out, once an island. The camp is the same for one offline player as for four.

#### Scenario: Solo meets the camp
- **GIVEN** one offline player landing on an island where the camp rolls
- **WHEN** the island's people are stood
- **THEN** the talker stands on the sand with one or two mates and their pile, and can be talked to and traded with

#### Scenario: The village always has them
- **GIVEN** a run whose coast cay is the fishing village
- **WHEN** the party lands there
- **THEN** the camp stands whatever its roll

#### Scenario: No camp on the first or the last island
- **GIVEN** any run seed
- **WHEN** the party stands on island 1 or the last one
- **THEN** no camp stands there
