## ADDED Requirements

### Requirement: A shout and the talk after it
What a person or a companion shouts over its head from a state of one way whose lines take turns SHALL count as heard by every player who is on the island to read it, by the same rule that picks the line on that player's screen ("A shout in other words"). A talk that plays that state after it SHALL give that player another line while there is one they have not heard this run, and then the one heard longest ago; so SHALL a talk after a talk. Nothing about it SHALL be sent, and it SHALL come back with a saved run. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, hungry and asked
- **GIVEN** one offline player beside Papo, who has just called out his first `hungry` line
- **WHEN** they talk to him
- **THEN** he says his second

#### Scenario: Out at sea
- **GIVEN** a lone player who has left the island
- **WHEN** somebody on it shouts
- **THEN** nothing counts as heard

### Requirement: A need told once
A talk with a companion in need SHALL give the lines of its most pressing need: a night's rest, a fire that is missing, food, water (before food once its flask is empty and it is as thirsty as its badge says), its pills. A need that companion told that player in a talk in the last 90 s SHALL be skipped, for its badge says it: the talk goes on to its next need, to its news or to small talk. When a loss holds for that player that the companion has not told them (a player dead, a companion dead, a player who came back, the raft broken, a companion left behind), its line SHALL come first and the need after it, in the same talk. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a friend and an empty belly
- **GIVEN** one offline player with a hungry Papo, whose companion El Chino has died on this island
- **WHEN** they talk to Papo
- **THEN** he speaks of who is missing and then of his hunger, in one talk

#### Scenario: Solo, asked again at once
- **GIVEN** a lone player to whom Papo has just said that he is hungry, after a night in the coast guard's hands
- **WHEN** they talk to him twice more, and once more two minutes later
- **THEN** he speaks of the arrest, then makes small talk, and then says he is hungry in other words

### Requirement: Now before then
In the state `noticias` of every companion the topics SHALL stand in this order: the losses (`murio`, `companero_murio`, `volvio`, `rota`, `companero_quedo`), what is happening now (`huracan`, `cielo`, `turbonada`, `neblina`, `caloron`), and then everything else. Each companion SHALL have a line for the hurricane while it blows (`huracan`), said in a talk, and then its line for the sky before it SHALL NOT hold. Papo, who may be met for the first time in it, SHALL have a greeting for the hurricane that comes before every other of his, for a stranger and for a face he knows; to a stranger he SHALL also say his name and his trade in it. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a favour can wait
- **GIVEN** a lone player who did a favour yesterday, with Marisol beside them while the hurricane blows
- **WHEN** they talk to her
- **THEN** she speaks of the hurricane

#### Scenario: Solo, first met in the hurricane
- **GIVEN** a lone player who has never talked to Papo
- **WHEN** they first talk to him with the hurricane on top of them
- **THEN** he tells them to hold on to the launch and who he is, and nothing more about the weather

#### Scenario: Solo, a known face in the hurricane
- **GIVEN** a lone player who has talked to Papo in five runs
- **WHEN** they first talk to him in this one with the hurricane on top of them
- **THEN** he tells them to hold on to the launch, and nothing more

### Requirement: Caught together
When a capture's outcome moves the party, each living companion taken along SHALL have the run flag `companion_<id>_caught`. A companion's lines about the capture SHALL be true of the one who says them: a line that only somebody who was elsewhere can say holds without that flag, and one that only somebody who was there can say holds with it, two ways at least for each case. So SHALL a line about a favour that says the companion heard of it from others: it does not hold for one who travels with the party. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, both in the boat
- **GIVEN** a lone player whom the coast guard took with El Chino beside them
- **WHEN** they talk to him
- **THEN** he complains of his own new file, and does not say that he heard about it

#### Scenario: Solo, he came later
- **GIVEN** a lone player caught before they met El Chino, who has joined since
- **WHEN** they talk to him
- **THEN** he speaks of it as somebody who heard

### Requirement: More to say on the trip
Each companion SHALL have, for as long as it travels with the party (the flag `companion_<id>_alive`), at least eight `chat` lines of its own for the trip, before the ones it has for anybody, taking turns with them. Nobody who has not joined, was left behind, stayed or died SHALL say one. Yunior SHALL keep, on the trip too, the chats that go with what became of his charger and of his uncle, and a chat that hints at a favour of his (his phone, his uncle's cap) SHALL be among the first five of its list, or he would never get to it. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, twelve talks
- **GIVEN** one offline player with Dayana in the party and nothing else to tell
- **WHEN** they talk to her twelve times
- **THEN** she says twelve different things, the eight of the trip first

#### Scenario: Solo, not yet
- **GIVEN** a lone player who has not asked Dayana along
- **WHEN** they talk to her
- **THEN** she says nothing about travelling with them

## MODIFIED Requirements

### Requirement: A hungry companion says so
At hunger at or under the badge tuning's `hunger_need_at` (30), a companion's need SHALL be food ("Tiene hambre"), and the host SHALL have it call out one of its `hungry` lines over its head, on every peer, as its hunger falls through that line, and not again until its hunger has been over that line by more than `hunger_rearm` (15); a talk while it is hungry plays its `hungry` lines ("A need told once"). Each of the ten companions SHALL have its own `hungry` (7 lines or more), `fed` (5), `food_full` (2) and `food_refused` (2) lines in Spanish and English, which take turns; a companion with a flask SHALL have 3 or more `flask_filled` lines and 2 or more `flask_empty`. A `fed` or `flask_filled` line SHALL NOT say that the belly or the flask is full, and each `food_refused` line SHALL let the player guess all three reasons: raw, spoiled or unknown. Solo: the same.

#### Scenario: The call
- **GIVEN** one offline player and Tomás at hunger 30.5
- **WHEN** his hunger falls under 30
- **THEN** he calls out a hungry line over his head once, and his badge reads "Tiene hambre"

#### Scenario: Every companion has its lines
- **GIVEN** the ten companions' talk files
- **WHEN** their states are read
- **THEN** each has that many hungry, fed, food_full and food_refused lines in both languages

#### Scenario: Four meals in a run
- **GIVEN** one offline player who feeds Papo four times
- **WHEN** he thanks them each time
- **THEN** he says four different lines

#### Scenario: Solo, a bite and hungry again
- **GIVEN** one offline player and Papo, who called out that he is hungry and was given food that left him at hunger 40
- **WHEN** his hunger falls under 30 once more
- **THEN** he calls nothing out, and his badge reads "Tiene hambre"

### Requirement: Feeding a companion
A player holding food at a living companion's talk point SHALL get the prompt "Darle de comer a <name>" ("Feed <name>"), unless a cure or its pill is in hand; what its flask takes (a coconut) is drink, never food. Food from a can is handed over by a player who carries what opens it (crafting-inventory "What opens a can"); without it there is no such prompt, the row over the companion says what is missing and nobody turns the can down. The hold SHALL, on the host, take one unit from the held slot and raise the companion's hunger by the hunger it gives a player, capped at 100; the companion says a `fed` line, or its `fed_poco` line when the food leaves its hunger no more than `hunger_rearm` (15) over the line where it is hungry, and nothing else of the food applies to it. What the food leaves (the empty can, the conch's shell) is the player's. Solo: a lone player feeds from their own bag.

#### Scenario: A cooked fish for Papo
- **GIVEN** one offline player holding a cooked fish beside Papo at hunger 20
- **WHEN** they hold interact on him
- **THEN** the fish is gone, his hunger is 55 and he says a fed line

#### Scenario: The prompt
- **GIVEN** a player holding a cooked fish beside El Chino
- **WHEN** the prompt shows
- **THEN** it reads "Darle de comer a El Chino"

#### Scenario: A coconut is drink
- **GIVEN** Papo at hunger 20 with a full flask
- **WHEN** one offline player holds a coconut out to him
- **THEN** the coconut stays in the bag, his hunger stays 20 and he says his flask is full

#### Scenario: Solo, a can for El Chino
- **GIVEN** one offline player holding a can of meat beside El Chino at hunger 20
- **WHEN** they carry no opener and look, and then carry a knife and hold interact on him
- **THEN** first the prompt is the talk's, with "Te falta con qué abrir la lata."; then the can is gone, his hunger is 50, he says a fed line, the knife wore by one use and the empty can is the player's

#### Scenario: Solo, only a bite
- **GIVEN** one offline player who feeds Papo at hunger 10 something that leaves him at 45
- **WHEN** he answers
- **THEN** he asks for the main course, and does not give thanks for a meal

### Requirement: Tania reads the patrol's log
A companion with PREDICT_PATROL_LOOP and no need SHALL show on its badge, on every peer, the seconds until the next patrol boat of its island is in sight ("Lancha en 1:20"), that it is here ("La lancha 'tá aquí"), or, in weather that keeps it in port, that it is there ("Lancha en puerto"), read from the boats' synced clock, state and vigilance; with no boat, nothing. A talk with it while a boat patrols SHALL play its `forecast_port` lines while the weather keeps it in port (nothing of the boat while the hurricane blows), its `forecast_anchored` lines while a boat lies at anchor with its crew in the water, its `forecast_here` lines while a boat is in sight, its `forecast_soon` lines when the boat is 45 s or less away, and else its `forecast_later` lines. A boat that is close or in sight SHALL come before her news; of any other she SHALL speak after her news, and make small talk after it.

#### Scenario: The launch away for half a minute
- **GIVEN** one offline player with Tania and a boat 30 s from its next pass
- **WHEN** the badges refresh
- **THEN** her badge says "Lancha en 0:30" and a talk warns that it comes soon

#### Scenario: Solo, the launch in front of them
- **GIVEN** one offline player with Tania while a patrol boat goes by
- **WHEN** they talk to her
- **THEN** she says it is there and to keep down, and not that it is coming

#### Scenario: Solo, no patrol in the rain
- **GIVEN** one offline player with Tania in a squall that keeps the boat in port
- **WHEN** the badges refresh and they talk to her
- **THEN** her badge says "Lancha en puerto" and she tells them to move while it stays there

#### Scenario: Solo, the crew has a swim all afternoon
- **GIVEN** one offline player with Tania, a boat at anchor with its crew in the water, and news she has not told
- **WHEN** they talk to her three times
- **THEN** she tells the news, then speaks of the swim and makes small talk, and the third time does so in other words

### Requirement: Ni muerto
Tomás SHALL ride only the boat, the turtle, the dolphins and the car; a raft, a board or a swim SHALL be refused with his refusal line, and a raft that leaves without him SHALL leave him behind.

#### Scenario: The raft
- **GIVEN** one offline player with Tomás beside them
- **WHEN** they launch the raft
- **THEN** the launch prompt named him, he calls out one of his two refusals, neither of which speaks of dying, and he is left behind

### Requirement: Word gets round
A person's `DialogueData` MAY hold a state `noticias`: lines whose `slot` names a topic and whose conditions say when it holds. The ten companions SHALL each have a line for a player who lies dead, a companion dead, a player who came back, a squall, fog, a heat wave, a raft broken in the crossing just ended, a companion left behind, a capture, a robbery by the smugglers, the hurricane gone, the hurricane coming and the hurricane blowing, the mangrove, the lighthouse key while its lamp is out, the rocky key, the shipwreck key and the last island; the people who stand on an island have a line for what they could know. The host SHALL keep the run flags `alguien_murio` (a player lies dead), `alguien_volvio` (one who died has come back), `murio_un_companero`, `se_quedo_un_companero` and `se_partio_la_balsa` (until the next landing), the last one also when the landing took the raft apart.

Each person SHALL tell each player a topic at most once a run, the first in file order that holds and was not told ("Now before then"), and what was told SHALL come back with a saved run. In a talk it SHALL take the place of an unconditioned `chat` line, go before a price or warning of the person's own trade, or follow the greeting of somebody the person knows from another run. It SHALL never be put in a stranger's introduction, a favour's offer or thanks, or a `chat` line with conditions of its own.

Ashore, the host SHALL let one companion at a time say its news over its head in a call window, the one who has spoken least this run first, when a player it has that news for is within 7 tiles. Everybody on the island reads the window, so everybody on the island has then been told. A topic SHALL be called out by one companion only on each island: the others have theirs on the next island, or in a talk. The first comes no sooner than 10 s after landing, then no sooner than 100 s apart, and no sooner than 60 s after a player or a companion is lost: each loss counts, a second one or somebody who came back and died again like the first, and one on the crossing counts from the landing. While every living player ashore is asleep none of these times SHALL run and nobody SHALL speak up; a player asleep while another is awake has not been told. A companion who is frightened, hiding, in the water or dead SHALL say nothing, and nobody SHALL speak up while the hurricane blows.

No line SHALL say how anybody died or laugh at a death ("Reírse de to'"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline; the topics of a dead or returned player hold only in a party.

#### Scenario: Solo, after a capture
- **GIVEN** a 1-player offline run in which the coast guard has written the player up and let them go on, and Mirta already met
- **WHEN** the player talks to her twice
- **THEN** the first talk brings up the planilla in the place of the small talk, and the second is small talk again

#### Scenario: Solo, a stranger
- **GIVEN** a lone player with a capture behind them who has never met Mirta in any run
- **WHEN** they talk to her
- **THEN** she introduces herself and offers her trade, with no news in it

#### Scenario: Solo, nobody pressed a button
- **GIVEN** a lone player ashore with El Chino beside them while a squall falls
- **WHEN** ten seconds have gone by
- **THEN** he says his line about the rain over his head, and does not say it again when the player talks to him

#### Scenario: Quiet when it counts
- **GIVEN** a lone player with two companions while the hurricane blows, or half a minute after one of three was lost
- **WHEN** time goes by
- **THEN** no companion speaks up

#### Scenario: A friend died
- **GIVEN** two players with Papo along, one of whom has died on this island
- **WHEN** a minute has gone by and the living player stands near Papo
- **THEN** Papo says he kept the friend's drink for them, once

#### Scenario: Solo, somebody drowned on the way
- **GIVEN** a lone player who lands without one of their companions, whom the sea took, and with another who has news
- **WHEN** ten seconds have gone by
- **THEN** nobody has said a word; a minute after the landing the other speaks of who is missing, and no two companions joke on that island

#### Scenario: Two players, one telling
- **GIVEN** two players on the island, one beside Papo and one far off, while Papo has news of the coast guard
- **WHEN** he says it over his head and then the second player walks up to him
- **THEN** he does not say it again

#### Scenario: Solo, one voice a thing
- **GIVEN** a lone player with Papo and El Chino beside them, who has driven El Tigre off
- **WHEN** Papo has said his line about it over his head
- **THEN** El Chino does not call out his on this island; he says it when the player talks to him, or over his head on the next one

#### Scenario: Solo, a loss before going to sleep
- **GIVEN** a lone player with two companions, one of whom has just died, who lies down and sleeps till morning
- **WHEN** they wake up
- **THEN** nobody has spoken of it yet; a minute later the other companion does
