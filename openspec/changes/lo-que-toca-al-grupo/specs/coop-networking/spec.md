## ADDED Requirements

### Requirement: The day's trip for a party
Every day SHALL have a second trip, for a party of 2 to 4, with its own number: the rule of "The day and its trip" over `diario|<year-month-day>|grupo`. Only the host SHALL choose it, from the page of the day or in the lobby, and choosing it in the lobby, or dropping it, SHALL make the lobby again on the connections there are ("The party's clave"). It SHALL need at least two players to start, unless it is one gone on with, and SHALL not start while a connected player has not been listed again (10 seconds at most, after which the host lets them go), the one exception to "The host starts at once" of "Rematch with the same party"; afterwards it goes on with whoever is left. A new trip SHALL always start in its own day: if the day has turned while the lobby waited, "Empezar viaje" SHALL make the lobby again with the new day's trip and say so, and start nothing. A trip asked for as a repetition, and one gone on with, SHALL keep their date and start whatever the day. The moment it starts, the day's try SHALL be spent for everybody in it, each in their own profile, on the host's date. A guest needs no finished run of their own: a friend's invitation is enough. A player who hosts alone can't start it: theirs is the lone player's trip, whose islands are others.

#### Scenario: Three friends in a lobby
- **GIVEN** a host, Papo and Dayana in an ordinary lobby on 13 March 2027 at 21:00 in Havana
- **WHEN** the host picks "Lo que toca hoy"
- **THEN** the three are listed again without having joined again, each lobby says it is that day's trip and which oficio its player got, and the trip that starts has the number 1643900648 on the three

#### Scenario: The day turns
- **GIVEN** a lobby of the day's trip open since before 07:00 UTC
- **WHEN** the host presses "Empezar viaje" at 07:05
- **THEN** nothing starts, the lobby has the new date's trip and says that the day changed, and a second press starts it

#### Scenario: One player hosting
- **GIVEN** exactly 1 player hosting the day's trip, with nobody joined
- **WHEN** they look at "Empezar viaje"
- **THEN** it is off, a line says the group's trip takes two and where the lone one is, and no try has been spent

### Requirement: Whoever already went
Each player's copy SHALL tell the host, when asking to join, the last 30 days on which it has a party's trip, under way, ended or with no result, each with that trip's own name ("A run knows its kind"), and nothing else of its profile; the host's own days count the same. When somebody in the lobby has already been on the day's trip in another party, a new trip SHALL start as a repeated one for everybody, and every lobby SHALL say who it is; when they leave before the start it SHALL count again. It is the one change of kind there can be ("A run knows its kind"), and only before the trip starts. A counted trip under way, or gone on with, SHALL refuse them, before they have a body on the island, with the line «Las islas de este viaje ya las viste, y el viaje cuenta. Cuando acaben, lo repites con ellos por amor al arte.» / "You've already seen this run's islands, and this run counts. When they're done, you can do it again with them for the love of it." The words are each copy's own and nobody checks them. A lone player's trip of the same day is another and is not counted here.

#### Scenario: Papo went last night
- **GIVEN** a lobby of the day's trip with a host, Dayana, and Papo, who was on it with other friends
- **WHEN** the trip starts
- **THEN** every lobby had said that Papo already went, the trip is a repeated one, no result changes, and the host's and Dayana's days are spent with no result

#### Scenario: Papo waits outside
- **GIVEN** the same lobby
- **WHEN** Papo leaves it and the host starts
- **THEN** the trip counts for the host and Dayana

#### Scenario: Out of one party and into another
- **GIVEN** Ñico, who began the day's trip with other friends and left it by the menu on island 2
- **WHEN** he joins this lobby the same evening
- **THEN** the lobbies say that he already went, and the trip starts as a repeated one

#### Scenario: Papo tries the door
- **GIVEN** that counted trip under way on its second island
- **WHEN** Papo asks to join
- **THEN** his join screen says why not, and no body of his lies on the island

#### Scenario: Solo, only alone
- **GIVEN** exactly 1 player who ended the lone player's trip of the day
- **WHEN** they join a friend's lobby of the party's trip
- **THEN** it counts, for them too

### Requirement: Coming in halfway
A player with no part in the day's trip who joins it under way SHALL play like any joiner, dealt the first of the day's four oficios that nobody has, neither in the trip nor in a part that waits in its file, and with the four taken, that of somebody who is not there (endings-progression "The oficio the day deals"), and their day SHALL be spent and marked as joined halfway; its result SHALL be the party's and go in no table. A player who was there when it started, dropped and came back, even as a new body, SHALL be one of those who started. A repeated trip SHALL change no result; whoever in it has no trip of that date yet SHALL have their day spent, written as gone for the love of it and with no result, because they have seen its islands. With exactly 1 player left aboard the rule is the same.

#### Scenario: Ñico on island 3
- **GIVEN** a party's counted trip on its third island, and Ñico, who has not been on it
- **WHEN** he joins and the party lands
- **THEN** his page says he came in halfway and how it ended, and he can't start the day's trip with another party as one that counts

#### Scenario: The bad line
- **GIVEN** Dayana, who started the trip, was gone for five minutes and joined again
- **WHEN** the party lands
- **THEN** her day is as the host's, without a mark

### Requirement: The party's result
A counted trip's result SHALL be the host's count ("The host counts the trip"), written by each player's copy in its own profile, the same for everybody who started, the dead included, but for their own oficio and the line they died with. When the host gives the trip up it SHALL be the result for everybody: the count SHALL reach the guests before the connection closes, and their screen SHALL say «Quien hospeda abandonó el viaje. Queda apuntada la milla 20.» / "The host gave up the run. Mile 20 goes in the book." A guest who leaves by the menu ends nothing: the trip goes on, their day stays under way and they can come back to it; if they are not back while the host still has that trip, its summary included ("The host counts the trip"), theirs is a day with no result. Whether it was finished another day is the host's to say, with the count. A player who never heard how it ended SHALL have a day with no result, closed when the day turns; if the host goes on with that same trip later and they are in it, it SHALL be under way again and marked as finished another day. No copy SHALL make up a result of its own.

#### Scenario: Two arrive
- **GIVEN** a host, Papo and Dayana, who started together, and Dayana dead on island 5
- **WHEN** the other two land on day 6 with nobody else
- **THEN** the three profiles say "Llegaron 2 de 3, día 6"

#### Scenario: Enough for one night
- **GIVEN** the same three at mile 20
- **WHEN** the host picks "Abandonar viaje" and confirms
- **THEN** the two guests read that it ends there and at which mile, and the three days say "Abandonaron en la milla 20"

#### Scenario: The host's light goes out
- **GIVEN** the same three, and a blackout at the host's on island 4
- **WHEN** the host never opens the trip again and the day turns
- **THEN** each guest's day says they did not see how it ended, and the host's page offers to go on with it

#### Scenario: One player hosting
- **GIVEN** a party's counted trip in which everybody but the host has left
- **WHEN** exactly 1 player, the host, lands
- **THEN** the result is the party's, with its largest size
