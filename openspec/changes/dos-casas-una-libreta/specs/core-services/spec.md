## ADDED Requirements

### Requirement: What each computer gave
The profile SHALL say how much of its runs, landings, points, lifetime counts, skill carried over and boosts bought was added on each computer, so that every one of those totals is the sum of what each computer gave and of what came before anybody wrote it down. Each save SHALL put whatever a total has moved since the last one, up or down, in this computer's part and in no other's. A computer SHALL be told by a short sum that names nobody, is made on that computer, and is not the same on two computers when the game's folder was copied from one to the other. A copy of the game that knows nothing of this SHALL carry it untouched, and what is played with it SHALL go in the part of the computer it was played on, at the next save of one that does. None of it SHALL be shown, change a total or make a save fail. The same with exactly 1 player, offline, with a store or without; in a party each player's own copy writes its own.

#### Scenario: Solo, from v1
- **GIVEN** one offline player with 40 runs in a profile of v1
- **WHEN** they play a run in v2
- **THEN** the profile says 41 runs, of which this computer gave 1

#### Scenario: Solo, points spent
- **GIVEN** one offline player with 6 points that this computer gave
- **WHEN** they buy a boost of 4
- **THEN** there are 2 points and this computer's part says 2

#### Scenario: Solo, v1 opened in between
- **GIVEN** a profile in which this computer gave 5 runs
- **WHEN** the player plays 2 more in a copy of v1, and then opens v2 and plays 1
- **THEN** this computer gave 8, and the total moved by 3

#### Scenario: Solo, the folder on a memory stick
- **GIVEN** one player who copied the game's whole folder from the laptop to the desktop
- **WHEN** they play a run on the desktop
- **THEN** it is in a part of its own and the laptop's is as it was

### Requirement: Two libretas put together
The game SHALL be able to join two profiles of one player that came from different computers, and the result SHALL hold what was played on both and nothing twice. For what each computer gave, the newer page of that computer SHALL stand; what came before SHALL count once when it is the same past and be added when it is another. Things kept for good (creatures, places, keepsakes, recipes, plants, looks, endings, logros, what was bought for the raft, lines read and heard) SHALL be all of both. The furthest island and mile SHALL be the greater. The log SHALL hold each run once, by the hour it ended, one that ended before one that was cut, and the last hundred. A choice (the last line, the cross, the raft's name and flag, the keepsakes that go along, the goal, the Experiencia level, the thing in the tin) SHALL be taken whole from the side that changed it last. A boost over its top rank SHALL give its points back. The result SHALL be the same whichever is joined to which, joining again SHALL change nothing, and joining SHALL never lower a total but by points spent. The same with exactly 1 player.

#### Scenario: Solo, two evenings offline
- **GIVEN** one player whose laptop and desktop both hold 10 runs, who then plays 2 on the laptop on Monday and 1 on Tuesday, and 4 on the desktop on Wednesday, with no internet
- **WHEN** the two are joined, on either
- **THEN** both say 17 runs, and every one of the 17 is in the log once

#### Scenario: Solo, points on both sides
- **GIVEN** 8 points on both; the laptop spends 4 and earns 5, the desktop earns 4
- **WHEN** the two are joined
- **THEN** there are 13 points

#### Scenario: Solo, one boost bought twice
- **GIVEN** a boost of one rank that costs 4, bought on the laptop and, before they had talked, on the desktop
- **WHEN** the two are joined
- **THEN** the player has it once and 4 points came back

#### Scenario: Solo, the machete in the tin
- **GIVEN** a machete in the tin on both computers
- **WHEN** the player takes it out on the laptop, and the two are joined on the desktop the next day
- **THEN** the tin is empty on the desktop

#### Scenario: Solo, a third computer
- **GIVEN** three computers that joined two by two in any order, some of them twice
- **WHEN** each has been opened once more
- **THEN** all three say the same

## MODIFIED Requirements

### Requirement: The days in the profile
The profile SHALL keep the last 100 dailies a player started alone, each by its date: the trip's own name, whether it is under way or ended, when it ended, on which computer it began, its sittings, its mark, its count ("The count of a trip") and what is needed to say again the line it ended with. It SHALL hold no text in any language. When two copies of the game save one profile, an ended day SHALL win over one under way, and of two under way the larger number of sittings. When the profiles of two computers are joined, of two ended trips of one date the one that ended first SHALL stand; of two under way each computer SHALL keep its own until one ends. A trip under way that began on another computer SHALL spend its day here and SHALL not be closed here for want of its file (the one exception to the mile 0 of "One try counts" for a lone player), and on its date the page SHALL say «Lo empezaste en otra computadora: allá lo sigues.» / "You started it on another computer. Continue it there." and start nothing. A copy of the game that knows nothing of dailies SHALL carry them untouched, and none of this SHALL make it set the profile aside. The profile leaves the player's computer only by "The libreta kept on Steam"; the same with exactly 1 player, offline.

#### Scenario: Solo, an old copy in between
- **GIVEN** a profile with five days in it
- **WHEN** a version of the game from before the daily opens it, plays a run and saves, and the new one opens it again
- **THEN** the five days are there

#### Scenario: Solo, two windows
- **GIVEN** two copies of the game open on one computer, and the day's trip ended in the first
- **WHEN** the second, which had read the profile before, saves something of its own
- **THEN** the day is still ended, with its result

#### Scenario: Solo, left for the evening
- **GIVEN** one player who left the day's trip on island 3 of the laptop, and whose desktop has joined that libreta
- **WHEN** they open the page of the day on the desktop, close the game, and that evening go on with it on the laptop
- **THEN** the desktop said that it is on another computer, and the laptop goes on from island 3 with one more sitting

#### Scenario: Solo, one try on each
- **GIVEN** one player who with no internet died at mile 27 on the laptop at noon and reached mile 60 on the desktop at three
- **WHEN** the two are joined
- **THEN** the day says mile 27 on both
