## ADDED Requirements

### Requirement: Nobody calls a downpour calm
A companion aboard SHALL NOT say a line of the moment `calma` ("Companions talk on a crossing") while the weather falling on the party is rain, a storm's, a squall's or any other. Its turn is not lost: once the rain has stopped the calm is told as ever, if it is true then. Host only; nothing more is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, rain on a sea with nothing in it
- **GIVEN** one offline player and one companion on a raft crossing with no danger near and rain falling
- **WHEN** the seconds go by that would bring a line about the calm
- **THEN** nobody says one, and with a dry sky somebody does

### Requirement: The informer knows whom he has seen
On a day after the one on which an informer first noticed the party, he SHALL call them as people he knows (his `call_morning` ways, by turns, true at any hour) and not as strangers who have just landed. While a squall keeps the island's launch in port and none of its people are ashore, his grace, his warnings and his signals SHALL stand still, and once a day he SHALL call that to a party that has been in his sight for some seconds of it (`call_rain`), whether he has informed already or not. The grace and the signals of the committee's watch, which goes by the same clock, SHALL stand still too. It is kept with the run. Solo the same.

#### Scenario: Solo, a second day on his cay
- **GIVEN** exactly one player, offline, whom Eusebio noticed yesterday
- **WHEN** he sees them on the new day
- **THEN** he calls "¡Día nuevo, compañero, y yo empezando a ver clarito! ¿Y el detallito?" or its other way, and not that everybody who lands gets written down

#### Scenario: Solo, Eusebio in the rain
- **GIVEN** exactly one player, offline, noticed by Eusebio as a squall ties the launch up
- **WHEN** the squall lasts longer than his grace
- **THEN** he says once that the launch comes when it clears, warns of nothing, tells nobody, and his grace goes on in the calm

#### Scenario: Solo, Fefa's lamp in the rain
- **GIVEN** exactly one player, offline, standing in the light of the committee's porch at night during a squall that ties the launch up
- **WHEN** Fefa's grace would run out
- **THEN** she tells nobody until the squall is over

### Requirement: The inspector knows whom he has stopped
Inspector Garrido SHALL greet a player of a party he has already fined in this run, or from which somebody has run from him, as somebody he knows, in words true of whichever of them he speaks to: he says the rule again and what paying in advance is worth, and does not introduce himself as to a stranger. Without either, his first greeting is as it was. Which of the two it is comes from the run's own flags. The same with exactly 1 player, offline.

#### Scenario: Solo, fined and then a talk
- **GIVEN** exactly one player, offline, whom he fined for a lobster a minute ago
- **WHEN** they talk to him for the first time
- **THEN** he says that the fine has made the introductions, and repeats the rule

#### Scenario: Solo, a runaway
- **GIVEN** exactly one player, offline, who ran from him, so that he called the boat
- **WHEN** they talk to him
- **THEN** he says that a flight is on record and that the boat has been told

### Requirement: The smugglers wait for the answer
Smugglers whose offer a player has heard less than 45 s ago (the file's `offer_wait_s`) SHALL still be there at dawn, and SHALL leave once that time is up or once 45 s of the day have gone by, whoever asks them again meanwhile. Whoever says yes in that time is dealt with as at night. Solo the same.

#### Scenario: Solo, an offer at the last minute
- **GIVEN** exactly one player, offline, who hears the whole offer 2 s before dawn
- **WHEN** dawn breaks
- **THEN** they are still on the beach, a second talk pays them, and with no second talk they are gone within 45 s

### Requirement: The most heard lines take turns
What a companion says in almost every run SHALL have more than one way, and the least recently heard SHALL come first. Each of the ten companions SHALL have at least two ways of answering a bite that leaves it almost as hungry (`fed_poco`), three for Papo and Marisol; two whispers for the guard ashore (`guardia_en_tierra`); at sea two lines of the moment `turbonada` and three of `lancha`; and two lines about a favour the party did (`favor`) that hold while it travels with the party and that say what they speak of, for they may come half an hour after it. A line of `lancha` SHALL be true of the Cuban and of the American cutter, and whether it saw the raft or not; a whisper SHALL still ask for silence, for stillness or to get down. Dayana SHALL thank whoever bandages her in two ways, and Ramón SHALL ask for the nails of La Esperanza II in three, each asking for the same three nails and promising the same ride. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three small bites
- **GIVEN** exactly one player, offline, with a hungry Papo beside them
- **WHEN** they hand him three bites, each of which leaves him almost as hungry
- **THEN** he answers in three ways

#### Scenario: Solo, the guard lands twice
- **GIVEN** exactly one player, offline, to whom Papo whispered while a squad was ashore
- **WHEN** another squad lands and they talk to him
- **THEN** he whispers something else

#### Scenario: Solo, a favour in two runs
- **GIVEN** exactly one player, offline, who did a favour in two runs with El Chino in the party
- **WHEN** they talk to him in the second one
- **THEN** he speaks of the favour in other words than in the first

### Requirement: The blue raft in his own words each time
Each of Ramón's greetings for a face he knows that ends on his son's blue raft SHALL end on words of its own, so that whoever meets him run after run is not asked with the same sentence. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three runs in a row
- **GIVEN** exactly one player, offline, whom Ramón greets as an old friend, as somebody he met in another run, and as somebody he met by his boat
- **WHEN** they hear the three greetings
- **THEN** no two of them end on the same line

### Requirement: Rain is caught in a tarp
Nobody SHALL answer the rain by asking for jugs or bottles: only a rain catcher, which a tarp makes, fills in the rain. Whoever says what to do in a squall ashore SHALL name the tarp ("la lona"), in Spanish and in English. Words only. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a squall with company
- **GIVEN** exactly one player, offline, with a companion on an island where a squall breaks
- **WHEN** they talk to them
- **THEN** what the companion asks for is the tarp, which catches rain, and not a jug, which does not

### Requirement: Met in the hurricane, he says his name
Papo, met by a player who has never talked to him in any run while the hurricane blows, SHALL tell them to hold on to the launch and, in the same talk, his name and his trade. A player who has met him before SHALL hear only the first. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a stranger in the hurricane
- **GIVEN** exactly one player, offline, who has never talked to Papo
- **WHEN** they first talk to him with the hurricane on top of them
- **THEN** he says to hold on to the launch, and that he is Papo, a mechanic

### Requirement: The swim of the crew is not all she has to say
While a patrol boat lies at anchor with its crew in the water, a talk with Tania SHALL tell her news first; with none left she SHALL say a word about the boat, in one of at least three ways, and make small talk in the same talk. A boat in sight or about to be SHALL still come before both. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a long afternoon at anchor
- **GIVEN** exactly one player, offline, with Tania, who has heard of a favour, and a patrol boat at anchor
- **WHEN** they talk to her four times
- **THEN** she tells of the favour, and then three times something of the boat, never in the same words, with small talk after it

### Requirement: A quarrel comes in rounds
The rafters' quarrel ashore SHALL be told in rounds, the lines of one entry of its state. A question SHALL be answered as soon as it can have been read (`CallWindows.show_s`, never under 3 s), the next exchange SHALL come `argue_every_s` (7 s) after an answer, and after the last word of a round they SHALL rest `argue_rest_s` (50 s), both data, or longer once every round was told ("A quarrel told whole is left for a good while"). They SHALL NOT go on, nor hail anybody, while the only player near who sees them has a talk open on the host's screen, and no peer SHALL be shown a line of it over a talk of their own. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, walking past
- **GIVEN** exactly one player, offline, who comes near while they are about to ask one another something
- **WHEN** the question is said and the player goes on walking
- **THEN** the answer comes about 3 s later

#### Scenario: Solo, building beside them
- **GIVEN** exactly one player, offline, who works beside their camp
- **WHEN** a round of the quarrel is over and another is still untold
- **THEN** nobody shouts for 50 s, and then another round begins

#### Scenario: Solo, in the middle of a talk
- **GIVEN** exactly one player, offline, who is talking to one of the three
- **WHEN** the time for the next line comes
- **THEN** nothing is shouted until the talk is closed

## MODIFIED Requirements

### Requirement: The smugglers
A standing NPC with a smugglers file SHALL be the crew of a go-fast boat. Whether they turn up SHALL be one roll from the run seed and their id at the file's chance; on a run where they do not, they are never stood. They stand on a beach of a far island and SHALL be shown, with their talk point, only in the file's ashore phases (night); in other phases every peer hides them. The first time they see a visible player within the file's sight (never a hidden player or one under water), or when a player talks to them first, the island's roll SHALL decide the deal or the robbery at the file's deal chance, except that a party with a living player of one of the file's deal backgrounds, or one of its deal companions joined, always gets the deal. They leave on every peer, with a notice, once they have been paid, have robbed or lost everyone they saw, or at dawn after being seen ("The smugglers wait for the answer" for whoever has just heard their offer), and are not stood on that island again that run. One offline player meets them exactly as four do.

#### Scenario: By day nobody stands there
- **GIVEN** one offline player on the island where the smugglers were stood, at midday
- **WHEN** the host steps them
- **THEN** their figure is hidden, their talk point is off and they have seen nobody

#### Scenario: A hidden player is never seen
- **GIVEN** the same player hidden 3 tiles from them at night
- **WHEN** the host steps them for 12 s
- **THEN** they are ashore and have still seen nobody, and at dawn nothing has been taken

#### Scenario: A Músico always gets the deal
- **GIVEN** a solo Músico seen by them on an island whose roll says robbery
- **WHEN** the host steps them
- **THEN** tonight is the deal

### Requirement: Una persona es una persona
Solo is a first-class mode, so the game's Spanish SHALL speak to the player as one person: *tú*, and Caridad's *usted*. This covers what the people of the cays and the companions say, the HUD's notices, the crossing's lines and every description. A line SHALL say *ustedes* only in a variant for a party of two or more (`PLAYERS_AT_LEAST`), when it truly speaks to several (El Chino signing off to his listeners, a balsero shouting to his own people), or when it is official (a loudhailer, a radio station). In co-op each player reads or hears the line as said to them, so the same words serve one player and four. With exactly 1 player, offline, no line speaks to a crowd.

#### Scenario: Solo, what a lone player hears
- **GIVEN** every line of every talk, less those in a state or a line for a party of two or more
- **WHEN** they are read in Spanish, the clean variants included
- **THEN** none says *ustedes* or gives an order to several, except the lines that do speak to several

#### Scenario: Solo, the notices
- **GIVEN** one offline player who sees the drone, ties the family's boat and gets a reading from the GPS
- **WHEN** each notice shows
- **THEN** it asks "¿Lo saludas o te escondes?", says "el dueño te saca de aquí" and "ya sabes dónde 'tás"

#### Scenario: Caridad, one teacher to another
- **GIVEN** one offline player whose background is *Maestro*, alone, holding the two drums
- **WHEN** they hand them to Caridad
- **THEN** she gives the medal "de maestra a maestro", and speaks of nobody else's teacher
