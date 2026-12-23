## ADDED Requirements

### Requirement: What shows
At the hotel ("The hotel" of `island-generation`) a player SHALL pass for a guest while they wear a wristband between six in the morning and six in the evening and nothing shows. What shows is one of five things, asked in this order, of the player's body as the host has it and never of what a client says:

- **the rush**: they have run for 1 s, and until they have not run for half a second;
- **the crouch**: they have crouched for 1 s, in the open; the crawl of somebody with no energy left is not a crouch;
- **the hand**: the thing in their selected slot is a blade or a spear (a machete, a knife, a broken bottle, a spear); a big thing counts for the load and never for the hand, whichever slot is selected, and a ball is what a ball is on a beach;
- **the load**: something is in both their arms, or their bag holds more things of 2 or more each than fit under a towel, which is one with a towel on and none without; a tied sack or a closed cooler counts for every such thing that is in it, and for one if there is none;
- **the raft**: they are holding at the raft, at the workbench or at a building site, for anything but signing the raft out.

All of it is data. Nothing else ever shows: not the look, the clothes, the skin or the speech of anybody, not what the bag holds that is light, not blood, not hunger. Whoever is hidden, under water, fallen or held by an animal shows nothing, as nobody sees them, and neither does whoever lies down to rest. Swimming never shows. With exactly 1 player, offline, the same.

#### Scenario: Solo, a guest on the paving
- **GIVEN** one offline player with a wristband and a towel on, one plank and 3 rope in the bag, at ten in the morning
- **WHEN** they walk past the guard, 2 tiles from him, with nothing in hand
- **THEN** he greets them and says nothing else

#### Scenario: Solo, one too many
- **GIVEN** the same player with a second plank
- **WHEN** he sees them
- **THEN** what shows is the load, and once they set the planks down (the whole stack, as ever) nothing shows

#### Scenario: Solo, a tired guest
- **GIVEN** one offline player with a wristband whose energy is empty
- **WHEN** they cross the paving before the lobby at a crawl, in the guard's sight
- **THEN** nothing shows and he does not call them

#### Scenario: Solo, a bump on the run button
- **GIVEN** one offline player with a wristband who runs for 0.6 s and then walks
- **WHEN** the lifeguard is looking
- **THEN** nothing shows

#### Scenario: Solo, one pole in the selected slot
- **GIVEN** one offline player with a wristband and a towel on, whose selected slot is the one a pole has just gone into
- **WHEN** they walk across the lifeguard's sight
- **THEN** nothing shows

#### Scenario: Solo, a sack of poles
- **GIVEN** one offline player with a towel on and a tied sack with 4 planks in it
- **WHEN** the lifeguard sees them
- **THEN** what shows is the load

#### Scenario: Six colours of skin, by day
- **GIVEN** six players of one build, each with another look and outfit, with a wristband each
- **WHEN** they do the same things in front of the guard and the lifeguard
- **THEN** the same shows on all six, at the same step

### Requirement: The day passes
Zenaida SHALL have one wristband less than there are players who land, and at least one. She puts one on the wrist of each player who talks to her (in the bag, if one is on it already), one a player, until they are gone, at any hour, as the first thing she does after her first words, and says that a guest walks; from six in the evening to six in the morning she says right after it when the buffet opens and where to sleep until then. Whoever finds none left is told that it can be borrowed. A wristband is worn on the wrist, a place of its own on the body that takes nothing else off; it weighs nothing, is worth nothing to a trader, is handed over as anything else, is never taken back by the hotel, and is good every day from six to six for whoever wears it. Off this island it is a paper wristband. They are counted as the party lands, and a run taken up again at the hotel begins the island anew: they are all with her again. With exactly 1 player, offline, there is one.

#### Scenario: Solo, at four in the morning
- **GIVEN** one offline player who talks to Zenaida for the first time at four in the morning
- **WHEN** they have read her first words
- **THEN** they have a wristband on, she has said from when to when it is good and that a guest walks, and then where to sleep until the buffet opens

#### Scenario: Four of them
- **GIVEN** a host and three clients who all talk to her
- **WHEN** the fourth does
- **THEN** three have a wristband, the fourth is told to borrow one, and when a friend hands theirs over and it is put on, the fourth passes for a guest and the friend does not

### Requirement: The lifeguard
From six in the morning to six in the evening a lifeguard, Yordan, SHALL sit on his chair on the beach, at (10,32), and see 8 tiles in the open: the beach umbrellas and all the lounge chairs but the two farthest, (17,27) and (17,36), which are in the guard's half, and neither the landing nor the raft. He looks after the beach and asks nobody for a wristband: he minds only what shows ("What shows": the rush, the crouch, the hand and the load), of whoever he sees, guest or not. When something shows he blows his whistle and calls out by what it is, and the player has the same seconds to put it right or be out of his sight as with the guard ("Called by the guard"), with fewer the second and the third time within a minute, as there; the calls of the two count together. Whoever takes up one more big thing while he is calling them for their load has no seconds left. When none of the four shows any longer he says so and the call is over. If the seconds run out he calls Evelio, who walks that player out ("Walked to the stop") wherever his round was, and lets whoever he was asking be. While Evelio is already walking somebody out, or has not come back to his booth from it, nobody comes: the lifeguard says so, lets the player be and minds nobody until then. While he is on his chair whoever stands within his 8 tiles is his to mind, wristband or not, and the guard calls nobody there (no cell of the paving lies that near); a call belongs to whoever made it until it is over, so nobody is ever called by both at once. At six in the evening he climbs down, saying that the sea is closed, and walks off along the shore; he is on his chair again at six in the morning, whoever watches. He cannot be hurt, robbed or pushed. With exactly 1 player, offline, the same.

#### Scenario: Solo, no running
- **GIVEN** one offline player with no wristband who runs past the lounge chairs at noon
- **WHEN** they stop running within 6 s of his whistle, and walk on
- **THEN** he tells them to relax, and nothing else happens

#### Scenario: Solo, two umbrellas at a time
- **GIVEN** one offline player with a wristband and a towel on who takes a second pole in front of him
- **WHEN** 6 s go by with both in the bag
- **THEN** he calls Evelio, the picture goes black for 4 s, and they stand at the stop with neither pole and no towel, and with their wristband

#### Scenario: Solo, all of them in one walk
- **GIVEN** one offline player with a towel on, whom he has called for a second pole
- **WHEN** they take a third 2 s later
- **THEN** he calls Evelio at once, and the three poles are back on their cells

#### Scenario: Nobody comes
- **GIVEN** a host whom Evelio is walking to the stop, and a client whose seconds with the lifeguard run out
- **WHEN** the lifeguard calls him
- **THEN** he says that there is another one waiting, the client stays where they are, and he whistles at nobody until Evelio is back at his booth

#### Scenario: Solo, from the landing
- **GIVEN** one offline player at the landing by day, crouched, with a machete in hand
- **WHEN** they look about for 20 s
- **THEN** nobody called them

#### Scenario: Solo, one behind the other
- **GIVEN** one offline player who runs about the lounge chair at (17,30), 3 s into the lifeguard's call, as the guard comes down the paving
- **WHEN** the lifeguard's seconds are up
- **THEN** they were called once and walked out once

### Requirement: The buffet
At the ranchón, from six to six, Migdalia SHALL serve whoever wears a wristband: a plate is a hold of 3 s at the counter and is eaten there (20 hunger), and leaves an empty plate on the table beside it. Without a wristband that is good she serves advice; whoever has one she serves whatever shows. What gives a guest away here is not the guard's business but hers, and she is on the player's side: when somebody asks for a third plate the same day, or clears their own plate from the table (a hold of 1 s), she knows that they are no guest, says so, and from then on says tú to them. She gives a bag for the road (`pan_con_algo`, 1; for whoever cleared their plate a water pouch with it, `bolsa_de_agua`, 1), and one bread more for each player with no wristband on within the reach of a talk, once a day each, and serves that player nothing more that day. Each player has their own count and their own secret with her; a new day starts the count again and not the secret: whoever she knows she serves with other words, and at the third plate or a cleared one she gives the bag with its line alone. The table holds one empty plate a player, which only that player is asked to clear, and the next takes the place of the last. Nobody but the players ever clears a table; an uncleared plate is gone after 60 s. At six she closes, saying so. All numbers are data. With exactly 1 player, offline, the same.

#### Scenario: Solo, the third plate
- **GIVEN** one offline player with a wristband at hunger 30 at noon, with hunger drain stopped
- **WHEN** they ask for three plates, one after another
- **THEN** their hunger is 70, they have been found out, they have one bread with something, and a fourth press gets no plate

#### Scenario: Solo, somebody raised them well
- **GIVEN** one offline player with a wristband who has had one plate
- **WHEN** they clear it from the table
- **THEN** she asks who raised them so well, gives them bread and a water pouch and serves them nothing more that day, and no guard was called

#### Scenario: Two at one counter
- **GIVEN** a host who was found out and a client who has had one plate
- **WHEN** the client asks for another
- **THEN** she serves it and still takes the client for a guest, and the host's press still gets nothing

#### Scenario: Solo, the next day
- **GIVEN** one offline player she found out yesterday, with a wristband on
- **WHEN** they ask for a plate
- **THEN** she serves it saying that she knows what neighborhood they are from, and finds nobody out a second time

#### Scenario: Family
- **GIVEN** a host with a wristband who has had one plate, and a client without one beside them
- **WHEN** the host clears the plate
- **THEN** the host has two breads and a water pouch, and she says that family doesn't count

### Requirement: Doreen
A Canadian guest, Doreen, SHALL lie on the lounge chair at (13,30), on it and not beside it, day and night, in every hotel. She talks as Gary does, sees nothing, sells nothing and tells nobody. She takes whoever talks to her for another guest: the first talk is about the wristband they wear, or about the excursion they come back from; she gives Gary's towel, once a run, to whoever talks first; and after that she says one of her lines, the night's own by night. Her first words are said once a profile, and later runs open with another. With exactly 1 player, offline, the same.

#### Scenario: Solo, first beach
- **GIVEN** one offline player who never met her and lands at the hotel at four in the morning
- **WHEN** they talk to her twice
- **THEN** she asks whether they saw Gary and gives them his towel, and then says that at night nobody takes your chair

### Requirement: Gary's towel
When a player who carries or wears a hotel towel talks to Gary, on the mangrove, he SHALL take it, once a run, before anything else he has to say: he gives his sunglasses for it (`sunglasses`, 1), everybody within the reach of a talk gains 6 Ánimo, and once more in that run he speaks of the towel. What he asks for besides (his coconut) is as it was, before or after it, and no line of anybody's in that run says afterwards that he waits for a towel, the libreta's about him included. Without a towel he is as he ever was. With exactly 1 player, offline, the same.

#### Scenario: Solo, eleven days later
- **GIVEN** one offline player who left the hotel with a towel and lands on the mangrove where Gary is
- **WHEN** they talk to him
- **THEN** the towel is gone, they have his sunglasses, and the next talk is about his coconut as in any run

#### Scenario: Solo, no towel
- **GIVEN** one offline player who never saw the hotel
- **WHEN** they talk to him
- **THEN** nobody brings the towel, as ever

### Requirement: The other guests
By day the hotel SHALL have a few guests at the pool: two who float and two on its rim, with one line every 40 s, in turn (`lines.md`). Every peer draws them from the clock alone, as it does the show's ("The show"), and only whoever is within 10 tiles of the pool reads what they say. They see nobody, cannot be talked to, touched or pushed, and stand in nobody's way. They are there from eight in the morning to six in the evening. One of them is a Cuban whose cousin pays. With exactly 1 player, offline, the same.

#### Scenario: Solo, by the pool
- **GIVEN** one offline player who stands by the pool for 90 s at eleven in the morning
- **WHEN** they listen
- **THEN** they have read two different lines, and nobody has answered them

## MODIFIED Requirements

### Requirement: Called by the guard
The moment the guard sees a player who does not pass for a guest ("What shows"), and who is not on the ground the lifeguard minds ("The lifeguard"), he SHALL stop, turn to them and call out, and that player has 6 s (data) to be out of his sight: hidden, under water, or farther than he sees. The call names no reason but the path and the place: nothing about how anybody looks. To a player with a wristband that is good he says instead which of the five things shows, and the call ends the moment that player passes for a guest: he wishes them a good rest and goes on. If something else shows meanwhile, or the wristband comes off, is handed over or closes at six, the call goes on with the seconds it has left and is no second call; whoever puts a good wristband on in time is a guest. For the rush, the crouch and the hand there are never fewer than 3 s, however often. Whoever takes up one more big thing while they are called for their load has none left. Whoever passes for a guest he greets as he walks, once a day a player, and the first time after he has walked them out he welcomes them as somebody new. At six in the evening he tells whoever is in his sight with a wristband that it is done for the day, and from then on they are called as anybody. Everybody on the island reads it, and a mark over the called player shows the seconds running out ("Whom he means" of `ui-shell`). It stops nothing the player is doing, but whoever is lying down to rest is got up. The seconds run on while they are out of his sight, and whoever he sees again before they are up has what is left of them. When the last of the seconds he gave are up and none of those he called is in his sight, he says so and goes on, held up by as long as he stood there. If the same player is called again within 60 s they have 3 s, and a third time within 60 s of the second, none: he walks them out at once. Several players in his sight are called at once, each with their own seconds. Whoever is still in sight when theirs run out is walked out ("Walked to the stop"), with everybody still in sight whose seconds end at that same moment; those who have seconds left are let be. A press on him while he is asking is an answer: the player tells him the truth, he walks that one out at once and lets the others be. At any other time he has no prompt. A player who falls, dies, sails or drops from the game while called is no longer called. The first time a player is ever called for being there, a notice says what to do; whoever is called for what shows reads the one of "Guest, or what shows" of `ui-shell` instead, and never both at once. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, on second thoughts
- **GIVEN** one offline player with a wristband and a machete in hand, whom he has just called at ten in the morning
- **WHEN** they put the machete in the bag within 6 s
- **THEN** he tells them to enjoy their stay and goes on, and they never left his sight

#### Scenario: Solo, six o'clock
- **GIVEN** one offline player with a wristband, 3 tiles from him, as the clock strikes six in the evening
- **WHEN** they stay where they are
- **THEN** he says that the wristband is done for the day, and they have 6 s to be gone

#### Scenario: Solo, one thing for another
- **GIVEN** one offline player with a wristband whom he called for running 2 s ago
- **WHEN** they stop running and crouch, and stay crouched
- **THEN** the same 6 s run out, and he walks them out

#### Scenario: Solo, a third bump
- **GIVEN** one offline player with a wristband whom he has called twice within a minute for running, and who stopped both times
- **WHEN** they run past him a third time and stop within 3 s
- **THEN** he wishes them a good rest and goes on

### Requirement: Walked to the stop
A player who is walked out, by the guard's own call or because the lifeguard called him, SHALL lose the picture for 4 s (data) while a line says how the walk went, one by how many times it has happened to them in the run, and then stand on the paving of the stop at the causeway's end, beside the guard, who says goodbye. The clock runs on, and they are on the island all the while for every rule that asks: nobody travels because of it, and the night is not hurried for the friends who sleep. Nobody is arrested, nothing is hit, no Ánimo is lost, and it is no capture: no flag of a capture is set, and with exactly 1 player the run goes on. Whatever they had in both arms is left where they stood; what belongs to the hotel goes back ("What goes back to the hotel"). Their companions come after them as always. For 20 s (data) after the goodbye he does not see that player, whose wristband is still theirs. He then walks back the way he came: up the causeway to his booth, and from there his round goes on toward the pool, seeing and calling on the way as on any stretch of it, so for some 46 s nobody guards the boats. Players whose seconds ended together are walked out together, each with their own line. Every peer shows him gone from his round, then at the stop, then on his way back.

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

#### Scenario: Solo, welcome
- **GIVEN** one offline player with a wristband whom he walked out at noon
- **WHEN** they walk back up the causeway half a minute later and along the paving until he sees them, with nothing that shows
- **THEN** he welcomes them to the hotel and asks whether it is their first time

### Requirement: The chambermaid
Zenaida SHALL stand by the clothesline of the hotel, day and night, 8 s from the landing and out of the guard's way, in every hotel. She is on the player's side and says tú: she tells a player who talks to her where the raft is while it is hooked, unless they have already been within 3 tiles of it, gives a wristband while she has one ("The day passes"), and gives one towel swan a run to whoever talks first (1 cloth). To a player whose raft is under 50, or who has none, while nobody in the party carries rope, she says where the curtains hang. After that she says what is of use at that hour: where the guard walks and how to hide from him, when the man of the boats comes and when he has lunch, or that everybody is at the show and the beach is theirs until twelve. To whoever wears a wristband that is good she says none of these: she says how a guest walks, what a towel is for, with none on, and, while the raft is hooked, that it can be signed for. She has a word about the cord while the player carries one, and about her cousin once the raft is free. The moment the raft is freed, or as soon after it as the guard is asking nobody, she calls down to the beach, once a run and only if nobody has talked to her yet; the call says who speaks and points to her. She never tells the guard anything, trades nothing and joins nobody. Her first words of all are said once a profile; later runs open with another. With exactly 1 player, offline, the same.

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
From nine in the morning to nine at night, but for his lunch from twelve to two, Cuco SHALL sit by the pedal boats, at (16,43), beside the thatched umbrella. He sees nothing but the hook: while he is there and not saying his line to somebody, no player he can see within 4 tiles of him can unhook the raft, but one who wears a wristband that is good can sign it out in front of him, whatever shows: he looks at boats and at his list ("Number seven" of `escape-routes`); a hold under way ends when he comes back, and he says that he looks after boats and not people; until six in the evening, the first time a player with no wristband on puts a hand on the hook in his sight, he asks instead whether they lost it, and says who has more. He calls nobody and remembers nothing. A press on him gets one of his three lines, one of which is the hour of his lunch, and for 10 s (data) from then on he looks at whoever pressed and at nothing else. He walks off along the shore at noon, saying so, and at nine at night, and is there again at two and at nine in the morning, whoever watches. Once number seven is off its hook, or if none ever hung there, he speaks of his list. He cannot be hurt, robbed or pushed. With exactly 1 player, offline, his lunch, the night and the show are that player's way.

#### Scenario: Solo, by day
- **GIVEN** one offline player with no wristband at ten in the morning, 1 tile from the hooked raft, whom he has already asked whether they lost it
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

#### Scenario: Solo, on the list
- **GIVEN** one offline player with a wristband at ten in the morning, 1 tile from the hooked raft, with three planks of their own in the bag
- **WHEN** they hold for 3 s
- **THEN** he has them sign, the raft is free, and there is a life vest in their bag
