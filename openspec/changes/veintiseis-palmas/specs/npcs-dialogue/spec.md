## ADDED Requirements

### Requirement: A person of one face
An NPC's spawn rule SHALL be able to name the variants it holds on (`variant_ids`): it then holds only on an island drawn as one of them, and a rule that names none holds as before. On a drawn island a rule's place (`poi_id`) SHALL be read from the layout's own named cells (`poi_cells`), and the person stands on the free dry cell nearest it, as beside a generated island's place. The content check SHALL refuse a variant that no island lists. With exactly 1 player, offline, the same.

#### Scenario: Solo, she works at the hotel
- **GIVEN** one offline player whose rule for the chambermaid names the coast cay, the hotel's variant and the clothesline
- **WHEN** they land on the hotel, on the village and on the standard coast cay in three runs
- **THEN** she stands beside the clothesline in the first, and on neither of the others

### Requirement: The guard's round
At the hotel ("The hotel" of `island-generation`) a guard, Evelio, SHALL walk the paved road from his booth to the pedal boats and back, day and night: 83 steps one way at 2.2 tiles a second, 10 s at the booth and 8 s by the boats, one round in 93.5 s (all data). His place is worked out from the island's clock and from one number, the second at which his round last set off from the corner by the pool toward the boats, never from where a player is, so every peer draws the same man on the same cell. The host sets that number as a party lands, at whatever hour, to the second of the landing: he is on their screen 3 s later and lights the raft from the 8th second to the 17th. Whatever holds him up is added to it. Whenever he comes to that corner between nine at night and midnight he SHALL stop there for the show ("The show"), and at midnight he sets off from it toward the boats; if midnight finds him anywhere else he does not jump, and goes on from where he is. He never leaves the paving. He sees whoever is within 5.9 tiles of him from six in the morning to six in the evening (a hair under 6, so that nobody on the west lounge chairs, 6 tiles from the paving, is his), and within 4 from then to six in the morning, when the lantern he carries lights exactly the ground he sees; while he stands at the show the stage is lit and he sees 6. What he can see is a living player on their feet or lying down to rest, visible, on the island, in play. Whoever is hidden (under a roof, crouched in scrub), under water, lying down fallen, held by an animal or aboard a crossing he does not see, and companions and everybody else who stands there are nobody's business. His keys are heard before he is seen. He cannot be hurt, robbed or pushed, and creatures take no notice of him. With exactly 1 player, offline, the same.

#### Scenario: Solo, where the light is
- **GIVEN** one offline player who lands at the hotel at two in the morning
- **WHEN** they watch from the beach for 94 s
- **THEN** his lantern comes down the paving within 3 s, stands by the pedal boats 8 s and goes back the same way, and the raft was within his light for between 8 and 11 s

#### Scenario: Solo, the free hours
- **GIVEN** the same player at the landing, at the tap, at the clothesline, under the ranchón or among the air mattresses
- **WHEN** a whole round goes by, at night or by day
- **THEN** he saw none of those places

#### Scenario: The same man on two machines
- **GIVEN** a host and a client at the hotel, and a guard who was held up twice, 6 s and 3 s
- **WHEN** both draw him at any second of the clock
- **THEN** he is on the same cell on both, 9 s behind the round that nobody held up

#### Scenario: Solo, midnight on the causeway
- **GIVEN** one offline player who was walked out of the front row at a quarter to twelve
- **WHEN** midnight comes
- **THEN** he is on the causeway or at his booth and nowhere else, his round goes on from there, and the stage is empty when he passes it

### Requirement: Called by the guard
The moment the guard sees a player he SHALL stop, turn to them and call out, and that player has 6 s (data) to be out of his sight: hidden, under water, or farther than he sees. The call names no reason but the path and the place: nothing about how anybody looks. Everybody on the island reads it, and a mark over the called player shows the seconds running out ("Whom he means" of `ui-shell`). It stops nothing the player is doing, but whoever is lying down to rest is got up. The seconds run on while they are out of his sight, and whoever he sees again before they are up has what is left of them. When the last of the seconds he gave are up and none of those he called is in his sight, he says so and goes on, held up by as long as he stood there. If the same player is called again within 60 s they have 3 s, and a third time within 60 s of the second, none: he walks them out at once. Several players in his sight are called at once, each with their own seconds. Whoever is still in sight when theirs run out is walked out ("Walked to the stop"), with everybody still in sight whose seconds end at that same moment; those who have seconds left are let be. A press on him while he is asking is an answer: the player tells him the truth, he walks that one out at once and lets the others be. At any other time he has no prompt. A player who falls, dies, sails or drops from the game while called is no longer called. The first time a player is ever called, a notice says what to do. With exactly 1 player, offline, the same.

#### Scenario: Solo, behind a bush
- **GIVEN** one offline player at the hedge under the lobby, (31..33,23), whom he has just called by night as he passes
- **WHEN** they crouch in the hedge within 6 s and stay there
- **THEN** he says that it must be the coffee, goes on with his round 6 s late, and nothing happened to them

#### Scenario: Solo, still unhooking
- **GIVEN** one offline player who is 2 s from freeing the raft when he calls
- **WHEN** they go on holding
- **THEN** the raft is free 2 s later, and they have 4 s left to be gone

#### Scenario: Solo, twice
- **GIVEN** one offline player who hid from him and came out in his light 20 s later
- **WHEN** he calls
- **THEN** he says that they know each other by now, and they have 3 s

#### Scenario: Six colours of skin
- **GIVEN** six players of one build who take the same steps past him, each with another look
- **WHEN** he sees them
- **THEN** each is called at the same step, with the same words

#### Scenario: One dances for the other
- **GIVEN** a host by the booth whom he calls, and a client at the raft
- **WHEN** the host steps out of his light, back in, out and in again within the minute
- **THEN** they had 6 s, then 3 s, and the third time he walks them out at once, and the client freed the raft unseen

#### Scenario: Solo, the truth
- **GIVEN** one offline player whom he has just called and who carries nothing of the hotel's
- **WHEN** they press on him
- **THEN** they say over their head that they came by sea, and he walks them to the stop without waiting for the seconds

### Requirement: Walked to the stop
A player who is walked out SHALL lose the picture for 4 s (data) while a line says how the walk went, one by how many times it has happened to them in the run, and then stand on the paving of the stop at the causeway's end, beside the guard, who says goodbye. The clock runs on, and they are on the island all the while for every rule that asks: nobody travels because of it, and the night is not hurried for the friends who sleep. Nobody is arrested, nothing is hit, no Ánimo is lost, and it is no capture: no flag of a capture is set, and with exactly 1 player the run goes on. Whatever they had in both arms is left where they stood; what belongs to the hotel goes back ("What goes back to the hotel"). Their companions come after them as always. For 20 s (data) after the goodbye he does not see that player. He then walks back the way he came: up the causeway to his booth, and from there his round goes on toward the pool, seeing and calling on the way as on any stretch of it, so for some 46 s nobody guards the boats. Players whose seconds ended together are walked out together, each with their own line. Every peer shows him gone from his round, then at the stop, then on his way back.

#### Scenario: Solo, thrown out with courtesy
- **GIVEN** one offline player with 2 inner tubes of the hotel's and a knife, in his light when their 6 s run out
- **WHEN** the picture comes back
- **THEN** they stand at the stop with the knife and without the tubes, their health and Ánimo as they were, no capture was marked, and the tubes lie by the pool

#### Scenario: Solo, faster than he is
- **GIVEN** the same player, set down at the stop at night
- **WHEN** they run back along the paving to the raft
- **THEN** they pass him, he says nothing, and they have at least 15 s at the raft before he comes

#### Scenario: Solo, he has told you that one
- **GIVEN** one offline player walked out for the third time in a run
- **WHEN** the screen is black
- **THEN** it tells of the right knee

#### Scenario: One is walked, three are not
- **GIVEN** four players, of whom he walks one out
- **WHEN** the picture goes black for that one
- **THEN** the other three see the island as before, with no guard on the paving for some 15 s and nobody by the pedal boats for some 50 s

#### Scenario: A friend dies meanwhile
- **GIVEN** a host and a client, the client 2 s into the black screen
- **WHEN** the host dies of thirst
- **THEN** nobody travels: the picture comes back at the stop and the client goes on

### Requirement: What goes back to the hotel
What the hotel is short of is, thing by thing, what it laid in its own rows (group `hotel`) less what still lies on their cells. When a player is walked out, the host SHALL take from their bag, what they wear and a tied sack included, and from what lies loose within 3 tiles of where they stood and is not on one of those rows' own cells, of each such thing the smaller of what is there and what the hotel is short of, and lay it back on those rows' cells, the empty ones first, with its hotel look. It asks nobody whose each thing was: whoever brought a rope of their own and has one of the hotel's gives back one. What has been put into a raft, its box or its stove, a building site or a teammate's bag stays there. The ones it does not count are what the beach has anyway (aloe, lighter, leaves, fruit, coconuts) and the chambermaid's swan. The black screen says that something went back. A run put down and taken up again finds everything laid as at the landing, and none of it in the bags. With exactly 1 player, offline, the same.

#### Scenario: Solo, one of theirs, one of yours
- **GIVEN** one offline player who landed with 2 rope, took one curtain cord, and is walked out with 3
- **WHEN** they look in their bag at the stop
- **THEN** they have 2 rope, and a cord hangs on that bungalow again

#### Scenario: Solo, once it is a raft
- **GIVEN** one offline player who put 4 poles into a raft and carries 2 more
- **WHEN** they are walked out
- **THEN** 2 poles are back, and the 4 are in the raft

#### Scenario: Solo, one that never left its place
- **GIVEN** one offline player who put 4 poles into a raft, carries nothing, and is walked out beside an umbrella that still stands
- **WHEN** the picture comes back
- **THEN** that umbrella stands where it stood, and the black screen said nothing of the hotel's things

#### Scenario: Handed over in time
- **GIVEN** a client with an air mattress who is called, and a host beside them, hidden
- **WHEN** the client hands it over and is walked out
- **THEN** nothing goes back

### Requirement: The chambermaid
Zenaida SHALL stand by the clothesline of the hotel, day and night, 8 s from the landing and out of the guard's way, in every hotel. She is on the player's side and says tú: she tells a player who talks to her where the raft is while it is hooked, unless they have already been within 3 tiles of it, and gives one towel swan a run to whoever talks first (1 cloth). To a player whose raft is under 50, or who has none, while nobody in the party carries rope, she says where the curtains hang. After that she says what is of use at that hour: where the guard walks and how to hide from him, when the man of the boats comes and when he has lunch, or that everybody is at the show and the beach is theirs until twelve. She has a word about the cord while the player carries one, and about her cousin once the raft is free. The moment the raft is freed, or as soon after it as the guard is asking nobody, she calls down to the beach, once a run and only if nobody has talked to her yet; the call says who speaks and points to her. She never tells the guard anything, trades nothing and joins nobody. Her first words of all are said once a profile; later runs open with another. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first talk
- **GIVEN** one offline player who never met her, at four in the morning, with the raft hooked at 70, who has not been near it
- **WHEN** they talk to her
- **THEN** she says that they are no guest, that she has a cousin just like them, where the raft is, and gives them a towel swan, and the talk's later presses tell of the guard's path and of hiding from him

#### Scenario: Solo, at the show
- **GIVEN** the same player at half past nine at night
- **WHEN** they talk to her again
- **THEN** she says that they are all at the show and that the beach is theirs until twelve, and there is no second swan

#### Scenario: Solo, off without a word
- **GIVEN** one offline player who went straight from the landing to the raft
- **WHEN** they free it with nobody asking them anything
- **THEN** she calls down that they are leaving without having seen the pool, once, and they can launch at that same moment

#### Scenario: Solo, nothing to tie with
- **GIVEN** one offline player who landed with a raft at 30 and no rope
- **WHEN** they have the swan and talk on
- **THEN** she speaks of the curtains in the bungalows

#### Scenario: Two of them
- **GIVEN** a host and a client who both talk to her
- **WHEN** the host was first
- **THEN** only the host has a swan, and each heard their own first words

### Requirement: The man of the pedal boats
From nine in the morning to nine at night, but for his lunch from twelve to two, Cuco SHALL sit by the pedal boats, at (16,43), beside the thatched umbrella. He sees nothing but the hook: while he is there and not saying his line to somebody, no player he can see within 4 tiles of him can unhook the raft ("Number seven" of `escape-routes`); a hold under way ends when he comes back, and he says that he looks after boats and not people. He calls nobody and remembers nothing. A press on him gets one of his three lines, one of which is the hour of his lunch, and for 10 s (data) from then on he looks at whoever pressed and at nothing else. He walks off along the shore at noon, saying so, and at nine at night, and is there again at two and at nine in the morning, whoever watches. Once number seven is off its hook, or if none ever hung there, he speaks of his list. He cannot be hurt, robbed or pushed. With exactly 1 player, offline, his lunch, the night and the show are that player's way.

#### Scenario: Solo, by day
- **GIVEN** one offline player at ten in the morning, 1 tile from the hooked raft
- **WHEN** they hold to unhook it
- **THEN** nothing is unhooked, he says that number seven is on his list, and no guard is called

#### Scenario: Solo, lunch
- **GIVEN** the same player at a quarter past one, 2 s after the guard has turned back from the boats
- **WHEN** they hold for 6 s
- **THEN** the raft is free and nobody called them

#### Scenario: Solo, before he opens
- **GIVEN** one offline player who slept under the ranchón and is up at seven in the morning
- **WHEN** they hold for 6 s with the guard out of sight
- **THEN** the raft is free

#### Scenario: One talks, one unhooks
- **GIVEN** a host and a client by day, the client at the raft
- **WHEN** the host presses on him and 2 s later the client begins to hold
- **THEN** the raft is free

### Requirement: The show
From nine at night to midnight the hotel SHALL have its show, on the stage by the pool: a trio and a singer who play the game's own son over and over, a few guests dancing, lights, and the guard with his face to the stage from the moment he gets there, which he says once a night. The beach, the bungalows and the boats are nobody's. The singer calls out as the show starts, every 25 s and at the end (`lines.md`). Everybody on the stage and round it is drawn by each peer from the clock alone: they see nobody, cannot be talked to or touched, and take up no cell anybody needs to walk through the paved rim. The rest of the day the stage is empty. With exactly 1 player, offline, the same.

#### Scenario: Solo, the hour to carry
- **GIVEN** one offline player who landed at half past ten at night and waited under the thatched umbrella until the guard went back to the pool
- **WHEN** they unhook the raft, mend it and launch it
- **THEN** nobody has called them, and the son was heard from the beach

#### Scenario: Solo, in the front row
- **GIVEN** one offline player who walks up to the stage at ten at night
- **WHEN** they are within 6 tiles of the guard
- **THEN** he calls them, show or no show

#### Scenario: Solo, a late start
- **GIVEN** a guard who is at his booth as the clock strikes nine
- **WHEN** the show starts
- **THEN** the trio plays without him, and he walks the paving to the pool and stops there about 30 s later
