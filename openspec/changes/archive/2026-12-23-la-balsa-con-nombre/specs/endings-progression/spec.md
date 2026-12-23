## ADDED Requirements

### Requirement: A name for the raft
Once a player owns every rank of every boost, their Experiencia points SHALL buy, from `raft_wares.tres`, names for the raft and things to fly from its pole; a page once opened stays open whatever is given back, also before the first purchase. What is bought SHALL be kept for good, at most one name and one thing on at a time; pressing one that is on takes it off. None of it SHALL change anything but words and pictures. The run's raft SHALL carry the name its host had on when the run began, on every peer and in a run left for later; one gone on with keeps its own. A second raft built in the run SHALL be "II", a third "III" and so on. A raft with a name SHALL be told by it: when it is built, at its own prompts, when it breaks and floats again at sea, on the summary beside the mile and in the log, if the run built one. With no name every text SHALL stay as it was. A name SHALL have at most 18 characters, be handwritten, name no real person, boat or brand, and make no joke of a death. With exactly 1 player, offline, the same: they are the host of their own run.

#### Scenario: Solo, the first name
- **GIVEN** exactly one player offline with every boost bought and 5 points
- **WHEN** they buy a name of 3 points and start a run
- **THEN** 2 points are left, and at the finished raft the prompt reads "Zarpar en" and that name

#### Scenario: Solo, before the boosts
- **GIVEN** exactly one player offline with 12 points who lacks one rank of one boost
- **WHEN** they press a name on the page
- **THEN** nothing is bought, and the page says that the boosts come first

#### Scenario: The second raft
- **GIVEN** a run whose raft has a name and was lost at sea
- **WHEN** the party builds another
- **THEN** every player reads the name followed by "II"

#### Scenario: Two players
- **GIVEN** a host whose raft has a name and a guest whose own profile has another one on
- **WHEN** they play together
- **THEN** both read the host's name, in the lobby and in the run, and the guest's profile keeps theirs

#### Scenario: A run left for later
- **GIVEN** a run left for later on a raft with a name
- **WHEN** its host takes the name off and goes on with it
- **THEN** the raft still has the name it left with

## MODIFIED Requirements

### Requirement: Experiencia points
Each island a run reached (the sandbar counts) SHALL bank 1 Experiencia point in the install's profile (max 12 banked). On the Recuerdos page the player SHALL buy ranks of boosts from `puntos_tuning.tres` (downed seconds, a thirst factor, an item to start with), which stay until given back for their points. The host SHALL apply each player's ranks once a run, keeping known boosts at most their top rank. In co-op each player spends their own. The run summary SHALL name the points a run banked, say when the bank holds no more, say once every boost is bought that points now name the raft (until the first thing for it is bought), and say nothing of points once they buy nothing at all. The secret cay is not an island reached and grants no point, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Bank cap
- GIVEN a player with 9 banked points
- WHEN a run that reached 6 islands ends
- THEN the player has 12 banked points

#### Scenario: Buying a boost
- GIVEN 4 banked points
- WHEN the player buys a rank of Soga on the Recuerdos page
- THEN 2 points remain and the next run starts with 1 rope

#### Scenario: Solo boosts
- GIVEN exactly one player offline who bought 2 ranks of Aguante at Experiencia level 1
- WHEN the run starts
- THEN the downed timer and a solo last stand are 25 s longer

#### Scenario: The detour pays nothing
- GIVEN a 1-player run that visited the secret cay between islands 3 and 4 and ended on island 4
- WHEN the run ends
- THEN it banks 4 points: the cay is not an island reached

#### Scenario: Solo, every boost bought
- **GIVEN** exactly one player offline who owns every rank of every boost and nothing for the raft
- **WHEN** a run ends
- **THEN** the summary says how many points they have and that these now name the raft, on the Recuerdos page

#### Scenario: Nothing left to buy
- **GIVEN** exactly one player offline who owns every rank of every boost, every name and everything that flies
- **WHEN** a run ends
- **THEN** the summary has no line about points
