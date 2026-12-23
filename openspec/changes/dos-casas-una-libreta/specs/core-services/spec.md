## ADDED Requirements

### Requirement: What each computer gave
The profile SHALL say how much of its runs, landings, points, lifetime counts, skill carried over, boosts and things for the raft was added on each computer, so that every one of those totals is the sum of what each computer gave and of what came before anybody wrote it down. Each save SHALL put whatever a total has moved since the last one, up or down, in this computer's part and in no other's, so that the sum says the new total; so SHALL a join, before it looks at anything else. A boost bought on two computers and given back on one SHALL be gone, and one that nobody touched SHALL stay as it is. A computer SHALL have a name made by chance, that says nothing of whose it is and is kept outside the game's folder: so a folder that was copied from another computer, put back from an older copy or deleted is told from one that stayed. A part that another copy of the folder may have gone on with SHALL never be written again, and this computer begins a new one. Without that name, because it cannot be written, the part the profile says is this computer's SHALL do. A copy of the game that knows nothing of this SHALL carry it untouched, and what is played with it SHALL go in the part of the computer it was played on, at the next save of one that does. None of it SHALL be shown, change a total or make a save fail. The same with exactly 1 player, offline, with a store or without; in a party each player's own copy writes its own.

#### Scenario: Solo, from v1
- **GIVEN** one offline player with 40 runs in a profile of v1
- **WHEN** they play a run in v2
- **THEN** the profile says 41 runs, of which this computer gave 1

#### Scenario: Solo, points spent
- **GIVEN** one offline player with 6 points that this computer gave
- **WHEN** they buy a boost of 4
- **THEN** there are 2 points and this computer's part says 2

#### Scenario: Solo, a boost that two computers bought
- **GIVEN** one player who bought the same boost of one rank on the laptop and on the desktop, which have been joined since
- **WHEN** they give it back on the laptop, close the game at once and open it again
- **THEN** the boost is gone, its price came back once, and the desktop says the same the next time it is joined

#### Scenario: Solo, v1 opened in between
- **GIVEN** a profile in which this computer gave 5 runs
- **WHEN** the player plays 2 more in a copy of v1, and then opens v2 and plays 1
- **THEN** this computer gave 8, and the total moved by 3

#### Scenario: Solo, the folder on a memory stick
- **GIVEN** one player who copied the game's whole folder from the laptop to the desktop
- **WHEN** they play a run on the desktop
- **THEN** it is in a part of its own and the laptop's is as it was

#### Scenario: Solo, an older copy put back
- **GIVEN** one player who saved the game's folder aside with 10 runs, played 3 more and put it back
- **WHEN** they play a run
- **THEN** it goes in a new part, and the page with 13 runs that may already be on Steam still says 13

### Requirement: Two libretas put together
The game SHALL be able to join two profiles of one player that came from different computers, and the result SHALL hold what was played on both and nothing twice. For what each computer gave, the newer page of that computer SHALL stand; what came before SHALL count once when it is the same past and be added when it is another. Two pasts are the same when their logs share a row of this same player's (its run, hour, number, oficio and end): a run that two people played together is in both logs, and makes them no kin. Of the same past each count SHALL be the greater of the two, no fewer runs than there are different ones among its own rows; what was bought in either SHALL be there, and the points SHALL be what the richer of the two was worth less what all of that costs, no fewer than none. Things kept for good (creatures, places, keepsakes, recipes, plants, looks, endings, logros, lines read and heard) SHALL be all of both. The furthest island and mile SHALL be the greater. The log SHALL hold each run once, by the hour it ended, one that ended before one that was cut, and the last hundred. A choice (the last line, the cross, the raft's name and flag, the keepsakes that go along, the goal, the Experiencia level, the thing in the tin) SHALL be taken whole from the side where the player changed it last; a copy of an old one that only arrived is no change, and what a profile from before this said SHALL give way to any change since, and stand over one that says nothing. A boost or a thing for the raft bought on two computers SHALL be there once and give the second price back, a boost sold on two SHALL pay once, and points spent twice on two different things SHALL be forgiven. A run that was counted when it was cut on one computer and went on on another SHALL be one run, with what it gave given once. What a later release wrote and this copy does not know SHALL be kept from both. The result SHALL be the same whichever is joined to which, but for a day under way on two computers ("The days in the profile"); joining again SHALL change nothing; and joining SHALL never lower a total but by points spent, nor what the points and their purchases are worth together. The same with exactly 1 player.

#### Scenario: Solo, v1 since the last time
- **GIVEN** one player with 5 runs of this computer's, who then played 2 more in a copy of v1
- **WHEN** they open v2 and the libreta here is joined with another computer's at that start
- **THEN** the 7 are counted, and what the other had

#### Scenario: Two people, one account
- **GIVEN** two players of one house who played v1 on a computer each, one run of them together, and one Steam account for the two
- **WHEN** the second computer reads what the first left on Steam
- **THEN** the two libretas have never met, and the player is asked

#### Scenario: Solo, two evenings offline
- **GIVEN** one player whose laptop and desktop both hold 10 runs, who then plays 2 on the laptop on Monday and 1 on Tuesday, and 4 on the desktop on Wednesday, with no internet
- **WHEN** the two are joined, on either
- **THEN** both say 17 runs, and every one of the 17 is in the log once

#### Scenario: A friend's run, cut on one and ended on the other
- **GIVEN** a guest whose run was cut and counted at island 3 on the laptop, whose battery died, and who went back into it from the desktop and landed
- **WHEN** the laptop is opened again and joins the desktop's libreta
- **THEN** both say one run, landed, and its points and skill are there once

#### Scenario: Solo, points on both sides
- **GIVEN** 8 points on both; the laptop spends 4 and earns 5, the desktop earns 4
- **WHEN** the two are joined
- **THEN** there are 13 points

#### Scenario: Solo, one boost bought twice
- **GIVEN** 4 points on both, and a boost of one rank that costs 4, bought on the laptop and, before they had talked, on the desktop
- **WHEN** the two are joined
- **THEN** the player has it once, there are no points, and nothing is owed

#### Scenario: Solo, the machete in the tin
- **GIVEN** a machete in the tin on both computers
- **WHEN** the player takes it out on the laptop, and the two are joined on the desktop the next day
- **THEN** the tin is empty on the desktop

#### Scenario: Solo, an old choice passing through
- **GIVEN** one player who named the raft "La Milagrosa" on the desktop on Monday and "Prima Yeya" on the laptop on Tuesday, with no internet
- **WHEN** a third computer joins the desktop's page on Wednesday and all three meet on Thursday
- **THEN** the raft is "Prima Yeya" on the three

#### Scenario: Solo, a third computer
- **GIVEN** three computers that joined two by two in any order, some of them twice
- **WHEN** each has been opened once more
- **THEN** all three say the same

## MODIFIED Requirements

### Requirement: The days in the profile
The profile SHALL keep the last 100 dailies a player started alone, each by its date: the trip's own name, whether it is under way or ended, when it began, on which computer, its sittings, its mark, its count ("The count of a trip") and what is needed to say again the line it ended with. It SHALL hold no text in any language. When two copies of the game save one profile, an ended day SHALL win over one under way, and of two under way the larger number of sittings.

When the profiles of two computers are joined, the same trip in both SHALL be the one that is further along, and if it ended in both, the one whose own result is in a store's table, or else the lower count. Of two trips of one date, a result that is in a store's table SHALL stand, and of two rows that tell that same result, the one of the computer it was played on, which knows more; then one that ended over one under way; and of two that ended, the one that began first. Of two under way each computer SHALL keep its own until one ends. A party's trips SHALL follow the same rules, and one that was closed with no result gives way to any other trip of its date and to a result of its own, and not to its own row still under way on another computer. A trip kept here whose date has another's result SHALL go on as a repeated one, so that nobody loses the island they were on.

These are the exceptions to "One try counts", which asks only this computer: the trip that stands may be one that began second, when it went to the table, or when it had ended and the other was still under way; and a trip under way that began on another computer SHALL spend its day here without its file, SHALL not be closed here at mile 0, and can be gone on with here only if its file came too.

A copy of the game that knows nothing of dailies SHALL carry them untouched, and none of this SHALL make it set the profile aside. The profile leaves the player's computer only by "The libreta kept on Steam"; the same with exactly 1 player, offline.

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
- **GIVEN** one player who with no internet set out on the laptop at noon and died at mile 27 at four, and on the desktop set out at one and reached mile 60 at three
- **WHEN** the two are joined, and no table has either
- **THEN** the day says mile 27 on both

#### Scenario: Solo, the table spoke first
- **GIVEN** the same player, whose mile 60 went to Steam's table at three
- **WHEN** the two are joined
- **THEN** the day says mile 60 on both, as the friends' line does

#### Scenario: Solo, the table's answer and the trip itself
- **GIVEN** one player who died at mile 40 on the laptop with the store's table there, and whose desktop took that result from the table
- **WHEN** the two are joined, on either
- **THEN** both say what the player died of, as the laptop did

#### Scenario: Solo, the party's left at home
- **GIVEN** exactly 1 player who hosted the day's trip on the laptop and put it down on island 3, and whose desktop has joined that libreta
- **WHEN** they open the desktop the next day, and then the laptop
- **THEN** the laptop still offers to go on with it

#### Scenario: Solo, halfway on one and ended on the other
- **GIVEN** one player with the day's trip on island 4 of the laptop, who ended another try of that day on the desktop
- **WHEN** the two are joined on the laptop and they go on with it
- **THEN** the page has the desktop's result, and island 4 is there to be finished for the love of it
