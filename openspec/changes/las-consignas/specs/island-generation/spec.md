# Spec Delta

## ADDED Requirements

### Requirement: Painted slogans
An island the slogan table names SHALL carry `per_island` of the table's slogans, each a sign drawn as a painted slogan on a free dry cell a player can walk to, and one found note. Which slogans, where, and the order the note gives SHALL be picked by the host from the run seed and the island's number after the island is built, without changing the generated island, and told to every peer and to each joiner, so every peer stands the same signs with the same words. Slogans keep the table's distances from the landing and from each other where the island allows. Every slogan is invented, in formal Spanish with an English translation, and shows a small mark under it; the note names the marks in order in the spoken voice. Reading a slogan or the note is the sign note and changes nothing by itself. A returning party finds them where they were.

#### Scenario: Solo lands on the island of the slogans
- **GIVEN** one offline player arriving on island 5
- **WHEN** the island has loaded
- **THEN** five slogans and one note stand on free cells, none on a person, and the note names the five marks in one order

#### Scenario: The same run, the same walls
- **GIVEN** the same island and seed
- **WHEN** the places are picked twice
- **THEN** the cells, the slogans and the order are the same

#### Scenario: Another island
- **GIVEN** the party is on island 4
- **THEN** no slogan and no note of this table stands there

### Requirement: The order and the cache
When a player reads a slogan, their peer SHALL tell the host, which counts the reading only if that player is alive, standing and within `reach_tiles` of that slogan, at most one per `read_gap_s`. The host SHALL follow the party's readings: the next slogan of the note's order moves the order on, any other reading starts it over (at one if it is the order's first slogan). A reading out of order SHALL change nothing else: no meter, no item, no patrol. When the order has been read whole the host SHALL tell every peer, and a buried cache SHALL show within `cache_tiles` of the order's last slogan. It is dug as any buried cache is (the same hold, the same cost by hand, the same tool verb), once, by the host, which lays the table's contents round the hole and tells every peer. One offline player can read the note, the order and dig; in co-op any player's reading counts.

#### Scenario: Solo reads the note's order
- **GIVEN** one offline player who reads the five slogans in the note's order, standing at each
- **WHEN** the last is read
- **THEN** a cache shows within 3 tiles of that slogan

#### Scenario: Out of order is harmless
- **GIVEN** one offline player who reads the slogans backwards and then two at random
- **THEN** no cache shows, nothing is given or taken, and their health is unchanged

#### Scenario: From afar
- **GIVEN** a peer that sends a reading while its player stands 5 tiles from the slogan
- **THEN** the host counts nothing

#### Scenario: Dug once
- **GIVEN** the cache shows
- **WHEN** a player completes the dig by hand
- **THEN** 2 chavitos, 2 tins, 1 rum and 1 flare lie round the hole, the digger spent the hand cost in energy, and a second dig gives nothing

### Requirement: The libreta keeps the slogans
The libreta of the player who read a slogan SHALL keep it: one entry per slogan a run, with its mark and its words in both languages, written when the sign note is put away. When the order is read whole every peer's libreta SHALL note it once. A dead player's libreta writes nothing, as for any note.

#### Scenario: Solo reads one slogan
- **GIVEN** one offline player who opens the sign note on a slogan and closes it
- **THEN** their libreta has one new entry with that slogan's words, on that island

#### Scenario: Read twice
- **GIVEN** the same slogan read again
- **THEN** the libreta has no second entry
