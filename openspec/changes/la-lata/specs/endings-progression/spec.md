## ADDED Requirements

### Requirement: The tin
From the sixth trip the profile's book itself has seen begin (data), in a run that brings things from home ("What a run takes in"), islands 3 and 4 SHALL have a sign with an old tin beside it, both drawn as `docs/v2/art/la-lata.md` shows, on the free beach cell nearest the raft of those where a find could be buried, clear of the arrow's post, of the ways out, of whoever stands there and of the island's own buried find; an island with no such cell has none. The sign's words are in `lines.md`. The tin holds one thing. It is the exception to "A fresh run starts clean".

**Leaving something.** With the tin empty and a thing that fits in hand, one press SHALL put it in and say so, and for one second after that (data) the tin answers no press. The run's save and the profile's file SHALL both be written there and then, first the one that loses the thing: the run's when it goes in, the profile's when it comes out. If the first cannot be written nothing moves. So no crash and no closed window ever makes two of it, but for a thing found on that island that same day, which the island has again, once. What fits: a thing that can be carried, of 1.5 of weight or less, that has a worth, is not put on, does not rot, gives less than 10 of thirst, and is no plant still unnamed, no text, no keepsake, none of the secret's pieces, no errand's and no tied bundle (the ones refused by name are data). One goes in, but nails 4, rags 2, chavitos 2 and cigars 3 (data), and the rest of the stack stays in the hand. It keeps the wear it had. With nothing that fits in hand a press SHALL say what does. Until the party leaves that island, or puts the run down, a press takes the thing back out, as it was. After that it is for the next trip: on that same trip the sign and the tin SHALL stand on that island alone, if a run gone on with or a patrol brings them back to it and it is of the same kind, closed, and a press on it says so.

**Finding it.** What is in the tin SHALL wait for as long as it takes and nothing else can be put in one meanwhile, so while it waits no other island has the sign. In a later normal run, on whichever of islands 3 and 4 is of the same kind (a chain and its variants are one kind) the sign and the tin SHALL stand until it is opened, closed, with it inside. One press opens it: the thing goes to the bag, or to their feet when it is full, as worn as it was. From then on it counts as something they landed with (`core-services`, "Going on undoes nothing"), and the tin is empty and can take something again. A run that ends before that leaves it waiting.

**Somebody was there first.** One time in three (data) what is found SHALL be another thing, with a note, by the table in `lines.md`; a thing with no row of its own gives one chavito. Whether it was swapped SHALL come from the number of the run it was left in, so nothing done later changes it, and nothing SHALL say so before the tin is open. What is given is never water, never harmful and never a plant unnamed. The note opens, and the sign has it from then on. Nobody is seen, named or met, and nothing of the party's is ever touched but what was in the tin.

**The last page.** While something waits, the summary of a normal run SHALL say under "Para el próximo viaje", to whoever played it alone or hosted it, what was left and on what kind of island, and that somebody may have got there first; never that somebody has.

With exactly 1 player, offline, all of it is theirs: they leave it, and they find it.

#### Scenario: Solo, from one run to the next
- **GIVEN** one offline player on their sixth trip, on a reef that is island 3, with a flare in hand beside the tin
- **WHEN** they press, leave the island and drown, and in the next run land on a reef
- **THEN** the summary said what waits and where, the sign and the closed tin stand on that reef, and a press gives them the flare, or a lighter with its note, and the profile keeps nothing in the tin

#### Scenario: Solo, one in three
- **GIVEN** 3,000 run numbers
- **WHEN** a flare is left in each
- **THEN** 31 to 36 of 100 are swapped, and the same number always gives the same answer

#### Scenario: Solo, what fits
- **GIVEN** every item of the game
- **WHEN** each is asked
- **THEN** none of those that fit gives 10 of thirst, rots, weighs more than 1.5, is a text, a keepsake, a secret piece or somebody's errand; and both of a swap's things exist

#### Scenario: Solo, second thoughts
- **GIVEN** one offline player who has just put a machete with 12 uses left in the tin
- **WHEN** they press again before leaving
- **THEN** the machete is in the bag with 12 uses left, and the profile keeps nothing

#### Scenario: Solo, the run put down after leaving something
- **GIVEN** one offline player who landed on island 4 with a rope, left it in the tin and closed the game
- **WHEN** they go on with the run
- **THEN** the rope is not in the bag, the tin stands closed beside them, a press says it is for the next trip, and in that one it has one rope

#### Scenario: Solo, brought back
- **GIVEN** one offline player who left a rope on a reef that is island 3 and is caught by the cutter on the way out of island 4
- **WHEN** the patrol leaves them on island 3 again, which is still a reef
- **THEN** the sign and the closed tin stand there, and a press says it is for the next trip

#### Scenario: Solo, the run put down after finding it
- **GIVEN** one offline player who opened the tin, took a flare out and closed the game
- **WHEN** they go on with the run
- **THEN** the flare is in the bag and the tin is empty

#### Scenario: Solo, the same run's next reef
- **GIVEN** one offline player who left something on a reef that is island 3
- **WHEN** they land on another reef that is island 4 of the same run
- **THEN** no sign and no tin stand there

#### Scenario: Solo, a new player
- **GIVEN** one offline player on their fifth trip
- **WHEN** they land on islands 3 and 4
- **THEN** neither has the sign

#### Scenario: Solo, a post and a tin
- **GIVEN** 2,000 run numbers
- **WHEN** their islands 3 and 4 are built
- **THEN** wherever there is a tin, there is a cell from which only the tin answers, and it stands on nobody's place

#### Scenario: Solo, nearly there
- **GIVEN** one offline player on their tenth trip
- **WHEN** they land on island 5
- **THEN** it has no sign, whatever waits

#### Scenario: Solo, a tin on a kind of island that is gone
- **GIVEN** a profile whose tin names a kind of island this version does not have, or a thing it does not know
- **WHEN** a run is built
- **THEN** in the first case it waits on the reef, in the second it is empty, and nothing is written as an error on screen

## MODIFIED Requirements

### Requirement: The host's next number
When a run is built by the player who hosts it or plays alone, and neither a kept run nor anything else gives its number, the game SHALL draw eight numbers, the first as before and the rest from it, and start the run with the best of the eight. A number that deals something this player is not up to yet SHALL be passed over while they are drawn, and never be one of the eight: a neighbour ("A neighbour's turn") in a profile's first 2 trips; Felo ("Felo's turn") in the first trip the book itself has seen begin, El amarillo ("The man in yellow's turn") in the first 3 of those, and somebody for the raft ("The raft's turn") in the first 4, so whoever comes from an older version, whose book is new, has those trips without them too. While something waits in the tin ("The tin"), a number that offers its kind of island at neither of the forks out of islands 2 and 3 SHALL be passed over the same way. After 400 numbers drawn the eight are filled with whatever comes next. Of the eight, a number whose first two islands would both show the looks the last trip marked there SHALL come after every other; then the more points the better, 3 for each thing due on islands 1 and 2 and 1 for each due further on, each thing once and at its nearest place, those further on counted to 2 at most and all together to 3; and among equals the first drawn. A thing is due when the book never marked it or it has waited more than 10 trips ("The book of what came out"). The first trip of a profile SHALL count no points: it starts with the first of the eight. Choosing SHALL write nothing, SHALL draw once from the global dice, SHALL never give 0, and SHALL not look at the secret cay, the party's size or anybody's results. The numbers in this requirement are data. A guest's book plays no part. With exactly 1 player offline it is the player's own book.

#### Scenario: Solo, not the same two islands again
- **GIVEN** one offline player whose last trip showed the crescent and the standard coast cay
- **WHEN** they start 200 runs, each from that same book
- **THEN** none opens with both of those looks unless all eight numbers did

#### Scenario: Solo, what has waited longest enough
- **GIVEN** one offline player with 30 trips, whose book marks everything on trip 29 but the wedding, marked on trip 12 and so 19 trips waiting, and eight numbers of which only the fifth holds it
- **WHEN** a run is started
- **THEN** it starts with the fifth

#### Scenario: Solo, somebody who never gets far
- **GIVEN** one offline player with 30 trips who never passed island 3, and eight numbers that all bring many things due further on, of which only the fourth has the wedding, due, on island 2
- **WHEN** a run is started
- **THEN** it starts with the fourth

#### Scenario: Solo, no prize for a crowd
- **GIVEN** one offline player with 30 trips, whose book marks everything on trip 29 but two things, both marked on trip 12, and eight numbers of which the second brings one of them on island 2 and the sixth brings both
- **WHEN** a run is started
- **THEN** it starts with the second

#### Scenario: Solo, the first run ever
- **GIVEN** one offline player with an empty profile, and a first number drawn that deals a neighbour, a second that deals the clerk, a third that deals Felo, a fourth that deals El amarillo and a fifth that deals none of them
- **WHEN** they start a run
- **THEN** it starts with the fifth

#### Scenario: Solo, the second trip
- **GIVEN** one offline player on their second trip, and eight numbers of which only the third would open with other looks than the trip before
- **WHEN** a run is started
- **THEN** it starts with the third, and no neighbour comes in it

#### Scenario: Solo, four quiet trips
- **GIVEN** one offline player with an empty profile
- **WHEN** they start 1,000 runs for each of their first five trips
- **THEN** none of the first deals Felo, none of the first two deals a neighbour, none of the first three deals El amarillo, none of the first four deals anybody for the raft, and at least 400 of the second deal Felo, of the fourth El amarillo and of the fifth somebody for the raft

#### Scenario: Solo, a veteran with a new book
- **GIVEN** one offline player with 40 finished runs whose profile has no book yet
- **WHEN** they start their first four runs with this version
- **THEN** any of them may bring a neighbour, the first does not bring Felo, the first three do not bring El amarillo, and none brings anybody for the raft

#### Scenario: Solo, something waits in the tin
- **GIVEN** one offline player with a rope waiting in the tin on the lighthouse's kind of island, and 10 trips
- **WHEN** they start 1,000 runs, each from that same book
- **THEN** every one of them offers the lighthouse as island 4; and with an empty tin, between 640 and 780 do

#### Scenario: Solo, a run that was put down
- **GIVEN** one offline player going on with a kept run
- **WHEN** it is built
- **THEN** it has its own number and nothing was chosen

#### Scenario: The host's book, not the guest's
- **GIVEN** a host and a client with different books
- **WHEN** the host opens a lobby and starts
- **THEN** the number is the one the host's book chooses, and both peers stand on the same island

### Requirement: What a run takes in
Only a normal run SHALL bring what the profile has won: the host's Experiencia level, the keepsakes chosen, the practice carried, the recipes kept, the help bought with points, the plants known, the quicker notes of an animal already noted, the cross where the player last died, and what waits in the tin ("The tin"). In any other kind the run SHALL start at Experiencia level 0 with none of them, and the bought help SHALL stay in the profile unspent. What a player knows by having played SHALL come in every kind: who treats them as an old acquaintance, which lines they have heard, which places and animals they have already been told of. The look, the name and the comfort settings are the player's in every kind. It is the exception to what the requirements named in "What a run gives back" say the next run starts with.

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

#### Scenario: Solo, no tin in the daily
- **GIVEN** one offline player with 10 trips and a rope waiting in the tin on the reef
- **WHEN** a daily offers the reef and they land on it
- **THEN** no arrow and no page said so, no sign and no tin stand there, and the rope still waits for the next normal run

### Requirement: What a run gives back
A normal run and a daily SHALL count for the profile with everything a run gives: the count of runs and landings, the furthest mile and island, the last line for the sandbar's note, Experiencia, points, practice, recipes, plants, keepsakes, looks, the album's kills, the lifetime counts, the ending read and the line in the log. A repeated daily and a clave SHALL change none of them, however they end. In every kind the profile SHALL keep the animals seen and noted, the places told, the pages read and the lines heard. The cross and the tin SHALL be left and cleared in a normal run only. Practice SHALL be measured from the experience the run really began with, so a run that brought none counts all it earned. With exactly 1 player and with several the rule is the same, each on their own profile. It is the exception to every requirement that keeps something when a run ends: "Keepsakes", "Keepsakes opened by a favour", "Experiencia levels (world easing)", "Experiencia carry-over", "Experiencia points", "NPC memory" (the count of meetings), "Identified plants are kept", "Hairs and hats won", "Endings seen", "Run log", "What a run leaves counted", "How far the run got" (the furthest mile kept), libreta "Runs talk to each other" and ui-shell "A background opened by landing"; and, in a daily too, "The cross a run before left".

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

### Requirement: The between-runs layer is held to a measured band
The run bot's table SHALL measure difficulty with a careful player who knows only what it has seen (`--policies=attentive --sight=11`), over run seeds 1 to 20, solo and with four players. With nothing carried between runs that player SHALL win 35% to 55% of runs; at Experiencia level 0 with every keepsake opened (the Medalla and the Nudo chosen), every skill carried to its cap, every boost at its top rank and the best thing the tin can hold already in the bag as it lands on island 3 (`--meta=0`) it SHALL win at most 65%. The best thing SHALL be the one that wins most of those measured when the tin is built (`lata_tuning.tres`). The novice SHALL win at most 15% with nothing carried. The novice who carries everything at the top Experiencia level, alone (`--policies=novice --party=1 --meta`), SHALL win 35% to 55% (owner, 2026-12-22): the levels exist for that player. A change to the reefs, the sea, the norte or the last island is measured on that row too. A result within noise of a band's edge is judged over more seeds, not retuned. The permanent layer is held to that band by these numbers: carried skill XP never lifts a skill past level 2 (`experiencia_tuning.tres` `carry_cap_level`), the Nudo del pescador cuts rock and debris damage to the raft by 15%, and Vaso de agua, Soga and Cuero curtido have one rank each (Aguante two, Chispa one). The levels between are not held to a win rate: a level is gained per lost run and two are lost per landing, so a player settles where they land about one run in three. With exactly 1 player the same holds.

#### Scenario: A veteran's solo run
- **GIVEN** exactly one player offline at Experiencia level 0 whose profile owns every boost at its top rank
- **WHEN** the run starts
- **THEN** they carry 1 rope, 1 rain cup and 1 flint and steel, their thirst drains at ×0.95, and their downed timer is 20 s longer

#### Scenario: Carried skills stop at level 2
- **GIVEN** a profile that carries 500 Pesca XP
- **WHEN** a run starts
- **THEN** Pesca starts at 30 XP (level 2), and practice that run goes past it

#### Scenario: The knot
- **GIVEN** a raft whose living rider carries the Nudo del pescador
- **WHEN** a rock hits it
- **THEN** the raft takes 85% of the damage it would take without the knot
