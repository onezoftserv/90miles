# Spec Delta

## ADDED Requirements

### Requirement: The fisheries inspector
A standing NPC with an inspector file SHALL turn up on the share of runs its file gives, decided once from the run seed, on the island and beside the POI its spawn rule names. On a run where he does not turn up nothing of his applies. His lines are handwritten in Spanish and English and he speaks formally. He cannot be harmed and never moves.

#### Scenario: The same run, the same answer
- **GIVEN** a run seed
- **WHEN** the host asks twice whether he turns up
- **THEN** the answer is the same, and over 200 seeds he turns up on about half

#### Scenario: A run without him
- **GIVEN** one offline player on Ramón's reef on a run where he did not turn up, carrying 2 lobster beside Ramón
- **WHEN** 30 s pass
- **THEN** nothing is taken and Ramón says his own lines

### Requirement: Contraband in sight
While the inspector stands on the island, the items his file names are contraband. On the host, a living player he can see (not hidden, not submerged, within his day or night sight) who carries contraband SHALL be stopped, called on every peer. `halt_s` seconds later he SHALL inspect them: all contraband they carry and all loose contraband lying within `seize_tiles` of him or of them (not what still sits in a trap) is removed, and if anything was removed a fine is taken from one other thing they carry: of the stacks that cover `fine_value`, the one of lowest unit value, and of it the units that cover the fine; when no stack covers it, the stack worth most, whole. Things of the file's `fine_last_categories` (tools, what is worn) pay only when nothing else carried has value. A player with nothing of value pays none. A player found with nothing SHALL owe nothing. A stopped player who is farther than `run_tiles` from him before the inspection has run: the host SHALL bring the patrol sooner by the informer's call and the inspector SHALL signal with a noise the patrol's noise rule hears every `signal_every_s` seconds, until he is bribed or the day changes. A player who does not carry contraband, or passes hidden, or leaves it out of his reach, is never stopped. A stop is one player's; one offline player has every option and no rule needs a teammate.

#### Scenario: Solo carries it past him hidden
- **GIVEN** one offline player with 2 lobster, hidden, 2 tiles from him
- **WHEN** a second passes
- **THEN** they are not stopped

#### Scenario: Solo is inspected
- **GIVEN** one offline player with 2 lobster and 6 nails, visible, 2 tiles from him
- **WHEN** 6 s pass without their leaving
- **THEN** they have no lobster and 3 nails, and the run flag `inspector_fined` is set

#### Scenario: The knife is spared
- **GIVEN** a player inspected while carrying lobster, one nail, two chavitos and a knife
- **THEN** the fine is one chavito

#### Scenario: Solo runs
- **GIVEN** the same player stopped
- **WHEN** they are 10 tiles from him before the 6 s end
- **THEN** they keep the lobster, the patrol's boats that were away start their approach, `inspector_called` is set and a noise of 12 tiles is made at his feet every 20 s

#### Scenario: Dropped at his feet, left far off
- **GIVEN** a stopped player who drops the lobster where they stand, another lobster in a trap beside them and a third lying 12 tiles away
- **WHEN** he inspects
- **THEN** only the dropped one is gone

#### Scenario: Found clean
- **GIVEN** a stopped player who ate the lobster before the inspection
- **WHEN** he inspects
- **THEN** nothing is taken and no fine is charged

### Requirement: The bribe
A player who has met the inspector and holds out an item of value that is not contraband SHALL bribe him with the hold: the host takes the units of that one item that cover `bribe_value`, rounded up. The prompt offers this only while he is unbribed and the hand can pay. Bribed, he SHALL stop nobody and make no signal until the day changes. In co-op one bribe by any player covers the party.

#### Scenario: Solo buys the day
- **GIVEN** one offline player who has heard his greeting and holds a chavito (worth 5; the bribe is 4)
- **WHEN** they hold interact on him
- **THEN** the chavito is gone, and standing beside him with 2 lobster for 18 s they are not stopped

#### Scenario: The next day
- **GIVEN** he was bribed
- **WHEN** the day changes and a visible player carries lobster in his sight
- **THEN** they are stopped

### Requirement: Watched lines
While an unbribed inspector stands on the island, the NPC his file names SHALL say, for each of its dialogue states that has a `watched_` counterpart, that counterpart's lines in its place. What the NPC's favour asks, takes and pays SHALL NOT change. With no inspector, or once he is bribed, the NPC says its own lines.

#### Scenario: Ramón offers the favour quietly
- **GIVEN** one offline player meeting Ramón while the inspector stands there
- **WHEN** they talk
- **THEN** they hear Ramón's own greeting and then his watched offer

#### Scenario: The favour is the same favour
- **GIVEN** that player with 2 driftwood
- **WHEN** they talk again
- **THEN** the wood is taken, the lobster and rope are paid, and the lines are the watched ones

#### Scenario: Bribed
- **GIVEN** the inspector was bribed
- **WHEN** they talk to Ramón
- **THEN** Ramón says his own lines
