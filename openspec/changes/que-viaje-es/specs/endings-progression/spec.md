## ADDED Requirements

### Requirement: A run knows its kind
Every run SHALL be of one kind, decided by the host before its first island is made and never changed: **normal**; the **daily**, with its date; **repeated**, a daily played again; or a **clave**, a number somebody gave. A run SHALL also have a name of its own, new for each run and not worked out from its number, and the profile SHALL tell runs apart by it: two runs of one number are two runs. The log SHALL keep the run's number beside it. The kind given for one run SHALL not carry over to the next: a run started with nothing said is normal. A kind this copy does not know SHALL take nothing in and count for nothing. The same with exactly 1 player, offline, who is the host.

#### Scenario: Solo, nothing said
- **GIVEN** one offline player who presses "Jugar a solas"
- **WHEN** the run starts
- **THEN** it is a normal run with a number of its own and a name of its own

#### Scenario: Two windows on one number
- **GIVEN** two copies of the game on one computer, each ending a daily of the same number, one at mile 20 and the other at mile 38
- **WHEN** both have saved the profile
- **THEN** the log holds two runs and the count of runs is two more than before

#### Scenario: Solo, the run after a clave
- **GIVEN** one offline player who has ended a clave
- **WHEN** they go to the title and press "Jugar a solas"
- **THEN** the run is normal and brings what the profile holds

### Requirement: What a run takes in
Only a normal run SHALL bring what the profile has won: the host's Experiencia level, the keepsakes chosen, the practice carried, the recipes kept, the help bought with points, the plants known, the quicker notes of an animal already noted, and the cross where the player last died. In any other kind the run SHALL start at Experiencia level 0 with none of them, and the bought help SHALL stay in the profile unspent. What a player knows by having played SHALL come in every kind: who treats them as an old acquaintance, which lines they have heard, which places and animals they have already been told of. The look, the name and the comfort settings are the player's in every kind. It is the exception to what the requirements named in "What a run gives back" say the next run starts with.

#### Scenario: Solo, a veteran starts even
- **GIVEN** one offline player at Experiencia level 6, with two keepsakes chosen, 30 Pesca XP carried, a bought boost and all nine plants known
- **WHEN** a daily starts
- **THEN** thirst and hunger drain at the full rate, no keepsake is in the bag, Pesca starts at the oficio's own, the plants are unknown, and the boost is still in the profile for the next normal run

#### Scenario: Solo, a friend is a friend
- **GIVEN** the same player, who has met Ramón in three runs
- **WHEN** they talk to him in a daily
- **THEN** he greets them as somebody he knows

#### Scenario: Solo, no cross on the way
- **GIVEN** a profile whose cross waits on island 2
- **WHEN** a clave reaches that same island
- **THEN** no cross stands there, and it still waits for the next normal run

### Requirement: What a run gives back
A normal run and a daily SHALL count for the profile with everything a run gives: the count of runs and landings, the furthest mile and island, the last line for the sandbar's note, Experiencia, points, practice, recipes, plants, keepsakes, looks, the album's kills, the lifetime counts, the ending read and the line in the log. A repeated daily and a clave SHALL change none of them, however they end. In every kind the profile SHALL keep the animals seen and noted, the places told, the pages read and the lines heard. The cross SHALL be left and cleared in a normal run only. Practice SHALL be measured from the experience the run really began with, so a run that brought none counts all it earned. With exactly 1 player and with several the rule is the same, each on their own profile. It is the exception to every requirement that keeps something when a run ends: "Keepsakes", "Keepsakes opened by a favour", "Experiencia levels (world easing)", "Experiencia carry-over", "Experiencia points", "NPC memory" (the count of meetings), "Identified plants are kept", "Hairs and hats won", "Endings seen", "Run log", "What a run leaves counted", "How far the run got" (the furthest mile kept), libreta "Runs talk to each other" and ui-shell "A background opened by landing"; and, in a daily too, "The cross a run before left".

#### Scenario: Solo, a clave leaves no trace
- **GIVEN** one offline player with a full profile, in a clave
- **WHEN** they land with two companions, having killed a crab for the first time, and close the summary
- **THEN** the profile is what it was, but for the animals and places seen, the notes taken, the pages read and the lines heard

#### Scenario: Solo, a veteran's daily
- **GIVEN** one offline player who carries 10 Pesca XP and plays a daily with an oficio that starts at 0
- **WHEN** they earn 15 Pesca XP and land
- **THEN** the profile carries 25

#### Scenario: Solo, the ending goes on no other run
- **GIVEN** one offline player whose last normal run ended in death on island 3
- **WHEN** a clave lands
- **THEN** its ending plays, and the log's newest entry is still that death

### Requirement: A trip that does not count says so
The summary of a run that does not count SHALL show its totals, players and libreta as any other, and in the place of the prizes, the points and the box "Para el próximo viaje" one line: «Este viaje no suma. Pero lo bailao no te lo quita nadie.» / "This run doesn't count. But nobody can take the good times away from you." Its mile SHALL be compared with no earlier run's. Nor SHALL the question of "Abandonar viaje" or "Salir de la partida" say that anything is kept: on every island it is the one of a first island, a dead guest's is «Sales de la partida. Este viaje no suma.», and whoever leaves goes where they would from there (the exception to ui-shell "Abandoning a run" and to "A run that goes on without its player"). The same for one player and for each of a party. It is the exception to "The closest thing to win" and to the flag and the remarks about earlier runs of "How far the run got"; when no other remark fits, the line ends at «Milla 52 de 90.» / "Mile 52 of 90."

#### Scenario: Solo, a clave given up
- **GIVEN** one offline player on island 3 of a clave
- **WHEN** they pick "Abandonar viaje" and "Abandonar"
- **THEN** the question said "Este viaje se pierde.", the title shows, and the profile's points and log are what they were

#### Scenario: Solo, the summary of a clave
- **GIVEN** one offline player whose clave ends on island 4
- **WHEN** the summary shows
- **THEN** it says the mile, the days and how it ended, then that line, and names no point, prize, level nor earlier mark
