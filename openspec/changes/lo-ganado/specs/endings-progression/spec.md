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

### Requirement: Los que se quedan
A run whose party stays with the family (island-generation "The chair on the family's porch") SHALL end there, though its island names a next one, with an ending of its own: "Los que se quedan." It is no landing and no loss. The run SHALL be counted, bank its islands' points and open what any run opens, but it SHALL move no Experiencia level, count no landing and carry skills at a lost run's share. The summary's heading SHALL read "Se quedaron" for a living player, and the runs log SHALL name the run by that ending ("se quedaron en el cayo" for one logged before endings were kept). Every living companion of the run SHALL count as arrived, each with one line at the family's table; someone lost, player or companion, SHALL leave one plate that stays full. The scene SHALL play on the card, over a picture of the house at dusk with Rosita on her porch, the living in their own looks, one empty chair for each loss and Florida's lights across the water. The other endings' epilogue lines (the gull, the piling, the car) SHALL not show: they belong to a last crossing nobody made. Solo: one player's stay is the whole ending.

#### Scenario: Solo, the lone player stays
- **GIVEN** one offline player at Experiencia level 3 on the storm key, after the hurricane and a day in the bed
- **WHEN** they hold interact on the chair to the end
- **THEN** the summary reads "Se quedaron", the card opens on "Los que se quedan.", the profile stays at level 3 with one more run and no more landings

#### Scenario: A companion at the table
- **GIVEN** a run that stays with Dayana alive and Papo dead
- **WHEN** the scene plays
- **THEN** Dayana's line at the table shows, and so does the plate that stays full, and Papo has no line
