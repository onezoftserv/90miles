## ADDED Requirements

### Requirement: What a sign says next time
Whoever reads a sign with more than one text SHALL get, on their own screen, the first of its texts they never read, in this run or an earlier one of their profile, looking from the one it stands with on, and once all were read the one read longest ago. Read again in the same run, after a capture or in a run gone on with too, it SHALL say what it said the first time. Signs that stand with the same words are one sign. Nothing is sent. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the first board run after run
- **GIVEN** one offline player with a new profile
- **WHEN** they read the first board in each of four runs, on either sandbar
- **THEN** it says its plain text, then the second, then the third, then the plain one again, each with the ninety miles, the raft's parts and the night

#### Scenario: Solo, back on the coast cay
- **GIVEN** one offline player who read the crossed sticks, was captured and sent back, and lands on the coast cay again
- **WHEN** they read the sticks
- **THEN** they say what they said the first time

#### Scenario: Solo, two niches in one run
- **GIVEN** one offline player who read the Virgin's niche on island 3
- **WHEN** they look at another one on island 5
- **THEN** its text is another

#### Scenario: Two players at one board
- **GIVEN** a host with a new profile and a client whose player read the first board in an earlier run
- **WHEN** each reads it
- **THEN** the host's player reads the plain text, the client's the second, and nothing is sent

### Requirement: Every text of a sign says what it teaches
A sign's further texts SHALL be data of the sign, outside the island's own text and hash, in Spanish and English, each whole in the sign note. What is painted there and what the sign teaches SHALL be in every one of them. The sandbar's first board, the Virgin's niche and the broken raft SHALL have three texts; the coast cay's and the fishing village's signs, the twin sandbars' channel, the antenna, the pole of names, the dead light, the refrigerator and the blue hole two each.

#### Scenario: Solo, the wall that tells of the light
- **GIVEN** one offline player who read the guard post's wall in an earlier run
- **WHEN** they read it in this one
- **THEN** the painted slogan is the same, what is scratched under it is other words, and they still say to tie down flat or paddle out of the light when it finds you

## MODIFIED Requirements

### Requirement: Another sign on the next island
A paraje MAY list further signs, each in Spanish with its English. The run seed SHALL roll which of its signs comes first, by a seeded integer draw, and each island of the journey SHALL take the next, so two islands in a row that stand the same paraje never say the same, on every peer alike. A paraje met once a run stands with its first sign. What a player reads there is the one of its signs they have not read ("What a sign says next time"), looking from the one that stands. The camp of the ones who left has five signs; the stranded boat and the raft for sale have three each. A sign SHALL promise nothing that may not lie there: the raft for sale says of its rope, which half of them have, that it may be gone. The same with exactly 1 player, offline.

#### Scenario: Solo at the second camp
- **GIVEN** one offline player who read the camp's sign on island 1
- **WHEN** they find a camp of the ones who left on island 2
- **THEN** its sign is another one's

#### Scenario: One sign only
- **GIVEN** a paraje that lists no further signs
- **WHEN** it stands on any island
- **THEN** it says its one sign

#### Scenario: Solo at the camp in the next run
- **GIVEN** one offline player who read one of the camp's signs in an earlier run
- **WHEN** they read a camp that the run seed gives the same sign
- **THEN** they read another one's

### Requirement: Painted slogans
An island the slogan table names SHALL carry `per_island` of the table's slogans, each a sign drawn as a painted slogan on a free dry cell a player can walk to, and one found note. Which slogans, where, and the order the note gives SHALL be picked by the host from the run seed and the island's number after the island is built, without changing the generated island, and told to every peer and to each joiner, so every peer stands the same signs with the same words. Slogans keep the table's distances from the landing and from each other where the island allows. Every slogan is invented, in formal Spanish with an English translation, and shows a small mark under it; the note names the marks in order in the spoken voice. The first slogan a player reads in a run SHALL say how its mark was painted, "Abajo, chiquito y a brocha gorda, alguien pintó <mark>.", and says it whenever they read it again; every other one SHALL say it short, "Abajo, de la misma brocha: <mark>." Reading a slogan or the note is the sign note and changes nothing by itself. A returning party finds them where they were.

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

#### Scenario: Solo, one slogan after another
- **GIVEN** one offline player on island 5 who has read one slogan this run
- **WHEN** they read a second one, and then the first again
- **THEN** the second names its mark with the short words, and the first says what it said
