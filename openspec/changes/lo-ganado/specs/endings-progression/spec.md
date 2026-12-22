## ADDED Requirements

### Requirement: Endings seen
Each install SHALL keep the endings whose scene its player has read, in `user://perfil.cfg`. A player who died before the party landed reads none. The Recuerdos page SHALL list every ending: a read one by its name, any other as "¿?", each with one line on how it is reached. The run summary SHALL name the ending read, whether it is new, and how many of them are read. An ending's name and hint are read from its dialogue file. Nothing is synced between peers.

#### Scenario: A first landing alone
- **GIVEN** a new profile and exactly one player offline
- **WHEN** the player lands with nobody
- **THEN** the summary reads "Final nuevo: Solo. Llevas 1 de 6."

#### Scenario: An ending not read
- **GIVEN** a profile that has read only *Solo*
- **WHEN** the player turns the Recuerdos page to "Finales"
- **THEN** the other five read "¿?", and each says how it is reached when focused

#### Scenario: Dead before the landing
- **GIVEN** a party of 2 in which the client died and the host lands
- **WHEN** the summaries show
- **THEN** the host's profile keeps the ending and the client's does not

### Requirement: The closest thing to win
The run summary SHALL end what was won with one thing to try next: the closed keepsake whose count is furthest along, with that count; with none begun, a closed keepsake or an unread ending, a different one each run; with nothing left, no line. The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the summary's last line under "La experiencia" names Nudo del pescador and "(2 de 3)"

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read
- **WHEN** a run ends
- **THEN** the summary has no such line

## MODIFIED Requirements

### Requirement: Run log
Each install SHALL keep its last 8 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. A run with an ending SHALL be listed by the ending's name. The Recuerdos page SHALL show the last 4. A malformed entry in the file SHALL be dropped, not shown. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 8 logged runs
- WHEN another run ends
- THEN the profile still holds 8, and the oldest is gone

#### Scenario: A landing is listed by its ending
- **GIVEN** exactly one player offline whose fifth run landed alone on day 4
- **WHEN** the Recuerdos page shows
- **THEN** the Bitácora's first line reads "5 · Solo, día 4"

### Requirement: Experiencia points
Each island a run reached (the sandbar counts) SHALL bank 1 Experiencia point in the install's profile (max 12 banked). On the Recuerdos page the player SHALL buy ranks of boosts from `puntos_tuning.tres` (downed seconds, a thirst factor, an item to start with), which stay until given back for their points. The host SHALL apply each player's ranks once a run, keeping known boosts at most their top rank. In co-op each player spends their own. The run summary SHALL name the points a run banked, say when the bank holds no more, and say nothing of points once every boost is bought. The secret cay is not an island reached and grants no point, solo or co-op. (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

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

#### Scenario: Nothing left to buy
- **GIVEN** exactly one player offline who owns every rank of every boost
- **WHEN** a run ends
- **THEN** the summary has no line about points
