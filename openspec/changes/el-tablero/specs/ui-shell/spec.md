## MODIFIED Requirements

### Requirement: HUD layout
During a run the HUD SHALL keep to a 640×360 budget. The meters sit in one window inside (4,4) to (136,90), 132 wide, Salud first, each row the meter's own 7×7 picture, its label, a 50×7 bar at a fixed x and the value; Salud, Sed, Hambre and Energía always show, Ánimo and Calor only while they are not at rest ("Rows that rest hide"), Calor last, drawn as a thermometer (survival-meters "HUD bars"), and status rows follow only while they apply; the window is as tall as the rows on show. A label turns a steady orange at the warning step (50 or less, heat 50 or more) and a steady alert red at the critical one (25 or less, heat 75 or more), where the bar's outline and value also pulse; the label never pulses. Under the meters window, 2 px below its bottom edge and as wide as it, sits the raft chip while there is a raft ("Raft chip"). One window sits top-centre, centred on the screen, at (206,4) to (434,30): the clock's line and under it the journey's ("Journey row"); while the journey's line is hidden the window closes up to (206,4) to (434,20). The objective row sits under it inside (206,32) to (434,42), and the weather window to its right from (438,6), 10 px tall and as wide as its words. In co-op, teammates are listed top-right inside x 526 to 636, each with their name, a health bar over a thirst bar and a state word, and a teammate's name and health strip show over their head while health is not full. The bottom band is the inventory's and the centre holds no panel. An open sign note sits top-centre under the clock row, clear of the meters, the teammate list and the centre; the journey row and the objective row yield to it, and to any paper card whose rect reaches into their band. The libreta's paper card sits under the objective row at (200,44), 240 wide, clear of the meters and the teammate list, so both rows stay in view while it is read (under the note label while that shows); while the viewer rides a crossing, whose strip owns that band, it keeps the sign note's place and the rows yield to it. The interact prompt keeps clear of the card. The secret cay's needle sits at (438,20) to (462,44), and the note label at (140,46) to (500,66).

#### Scenario: Solo HUD
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is shown
- **THEN** it shows the meters, the clock row, the journey row, the objective row and the inventory strip, and no teammate list or quick-chat wheel

#### Scenario: Critical thirst
- **GIVEN** a player whose thirst is 20
- **WHEN** the HUD draws the thirst row
- **THEN** the Sed bar's outline and its value pulse while the label "Sed" is a steady alert red, and the pulse stops once thirst is above 25

#### Scenario: Warning step
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and heat 60
- **WHEN** the HUD draws the meters
- **THEN** the labels "Sed" and "Calor" are a steady orange, nothing pulses, and every other label is cream

#### Scenario: Teammate down
- **GIVEN** a co-op run with Papo downed
- **WHEN** a teammate looks at the HUD
- **THEN** Papo's block reads "Caído" beside his health bar, and his name and health strip show over his head

#### Scenario: The sign note keeps clear
- **GIVEN** a co-op run with three teammates listed and a sign note open showing the longest coast cay line
- **WHEN** the HUD is drawn
- **THEN** the note's rectangle overlaps none of the meters, the clock row, the teammate list, the inventory band or the centre, and the journey row and the objective row are hidden while the note is open

#### Scenario: The meters stay in their corner
- **GIVEN** a solo run, offline, with exactly 1 player who bleeds and has sunstroke, with Ánimo at 40
- **WHEN** the HUD is drawn
- **THEN** the meters window with its six meter rows and its "Insolación" and "Sangrando" rows lies inside (4,4) to (136,90), with Salud as its first row, and left of x 140, where the note label starts

#### Scenario: The rows under the clock
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the clock's line and the journey's share one window at (206,4) to (434,30), its middle the screen's, the objective row lies inside (206,32) to (434,42) centred under it, and neither overlaps the meters, the weather window, the needle's place, the note label, the teammate list's place or the crossing's strip

#### Scenario: The longest teammate block
- **GIVEN** a host with three clients, one named with 16 characters whose client is disconnected
- **WHEN** the host's HUD is drawn
- **THEN** the teammate list lies inside x 526 to 636 and y 4 to 90, shows that whole name and "Desconectado", and overlaps neither the clock row, the objective row, the needle's place nor the sign note's place

#### Scenario: The top band holds together
- **GIVEN** a solo run, offline, with exactly 1 player in a squall carrying the broken compass, with the objective row showing its longest line in Spanish and in English
- **WHEN** the HUD is drawn
- **THEN** the meters window, the clock row, the objective row, the weather window, the needle and the note label's place overlap none of each other, nor the teammate list's place (x 526 to 636), nor the crossing strip's places ((220,68) to (420,80) and (160,81) to (480,91))

### Requirement: Clock strip
The clock row SHALL show, left to right: the day count ("Día 2"; "Day 2"), from 1 at the run's start and never reset by travel, and beside it, in grey, the phase word ("Phase words"); a strip of one day from dawn to dawn, 10 s a pixel, coloured by phase (dawn, day with its midday stretch marked, dusk, night), with a sun-yellow marker at the time of day; and the time left behind its mark ("Time left before dark"). Drawing only. With exactly 1 player, offline, it reads the local sky and freezes with the solo pause.

#### Scenario: A solo morning
- **GIVEN** a solo run, offline, with exactly 1 player, on day 1 at 09:00
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 1", the moon mark with "11h" and "Mañana", and the marker stands an eighth of the way along the strip

#### Scenario: Travel keeps the day
- **GIVEN** a solo run, offline, with exactly 1 player, that reached the coast cay on day 2
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 2"

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/6 madera" behind a small yellow flag, in a thin dark window inside (206,32) to (434,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top-left corner is at (200,44), under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea covers the row
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card is at (200,22), the objective row and the journey row are hidden, and both show the moment the card leaves

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/6 wood"

### Requirement: Journey row
The HUD SHALL show the run's progress in the top window's second line, at (210,17) to (430,27), under the clock's: on the left the words "Milla %d de %d" ("Mile %d of %d"), the miles from Cuba of the island the party stands on and the journey's total (`Journey.mile_at`, `Journey.total_miles`); on the right, starting where the day's strip starts above it, a track of the whole journey, to scale, with one pip per stop at its mile (cream once reached, sun yellow and taller for the island the party stands on, dark ahead) and a green land mark at the far end. The island is the island keeper's current index, the same on every peer. During a crossing the miles advance with that crossing's progress (`Journey.mile_between`), the island left counts as reached and a sun-yellow marker stands on the track at the miles sailed. A crossing to or from an off-graph island (the secret cay) is no leg of the journey: the row keeps the mile of the island left from its start to its end and the marker rests on that island's pip. The row is hidden while a sign note is open, while a paper card shows in its place and while a screen is over the run. A journey of other stops and miles is a data edit (`journey.tres`). Drawing only: it reads what the peer already holds and sends nothing. With exactly 1 player, offline, it reads the local run.

#### Scenario: The sandbar
- **GIVEN** a solo run, offline, with exactly 1 player on island 1
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 0 de 90", its first pip is the current one and the other five are ahead

#### Scenario: The first reef
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90", pips 1 and 2 are reached, pip 3 is the current one and pips 4 to 6 are ahead

#### Scenario: The last island
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 70 de 90", pips 1 to 5 are reached and pip 6 is the current one

#### Scenario: Halfway through a crossing
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through the crossing that leaves island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 28 de 90", pip 3 is reached, no pip is the current one, and the marker stands between pips 3 and 4

#### Scenario: The final crossing
- **GIVEN** a solo player, offline, with exactly 1 player, at the end of the crossing that leaves island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 90 de 90"

#### Scenario: Every peer reads the same miles
- **GIVEN** a host and a client on island 4
- **WHEN** both HUDs are drawn
- **THEN** both rows read "Milla 35 de 90" with the same pips

#### Scenario: Every peer reads the same crossing
- **GIVEN** a host and a client riding the crossing that leaves island 1, 18 s into a 40 s crossing
- **WHEN** both HUDs are drawn
- **THEN** both rows are at sea, read the same mile to within 1, and show island 1 as reached

#### Scenario: A crossing to the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through a crossing from island 3 to the secret cay
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90" and the marker rests on pip 3

#### Scenario: A crossing from the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, who reached the secret cay from island 2 and is halfway through the crossing that leaves it
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 6 de 90", and on arrival on island 3 it reads "Milla 20 de 90"

### Requirement: Raft chip
While the session has a built raft on the island (built there, or beached by a crossing) and during a crossing on a vessel, the HUD SHALL show the raft chip: a dark window 2 px under the meters window, as wide as it and 19 px tall, with a small raft and the words "Balsa %d/%d" ("Raft %d/%d": the integrity rounded up, and its maximum), one pip per fitting a raft can take, in the catalog's order (clavazón, defensas, toldo), cream when the raft has it and dark when not, and under them a 5 px bar of the integrity over its maximum. The words and the bar are cream, the warning orange while the integrity is under the launch's warning line (`launch_warn_below`, 50) and the alert red while it is under the refusal line (`launch_refuse_below`, 30). Ashore the chip reads the raft's state as the host sends it to every peer; at sea it reads the vessel of the viewer's crossing with the crossing strip's words, and the strip then leaves its own integrity words out and gives its whole width to the track. A vessel that is not a raft keeps the strip's steps (orange at half its maximum or less, red at a quarter or less) and shows no fitted pip. With no raft, for swimmers, and while a screen is over the run, there is no chip. It never moves or blinks. Drawing only. With exactly 1 player, offline, it reads the local raft.

#### Scenario: No raft yet
- **GIVEN** a solo run, offline, with exactly 1 player and an unfinished raft site
- **WHEN** the HUD is drawn
- **THEN** no raft chip shows

#### Scenario: A raft just built
- **GIVEN** a solo run, offline, with exactly 1 player, who finishes the raft with only the four always-on meter rows on show
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 100/100" in cream at (4,52) to (136,71), with three dark pips and a full bar

#### Scenario: A worn, fitted raft
- **GIVEN** a solo run, offline, with exactly 1 player, and a beached raft at 44 of 120 with the clavazón and the toldo
- **WHEN** the HUD is drawn
- **THEN** the chip reads "Balsa 44/120" in orange, its first and third pips are cream and its second dark

#### Scenario: A raft the launch refuses
- **GIVEN** a solo run, offline, with exactly 1 player, and a raft at 29
- **WHEN** the HUD is drawn
- **THEN** the chip's words and bar are the alert red; at 30 they are orange and at 50 cream

#### Scenario: At sea
- **GIVEN** a solo player, offline, with exactly 1 player, crossing on a raft at 70 of 100
- **WHEN** the HUDs are drawn
- **THEN** the chip reads "Balsa 70/100" under the meters, and the crossing strip shows its track across its whole width with no integrity words

#### Scenario: The chip follows the meters window
- **GIVEN** a solo run, offline, with exactly 1 player, with a raft, whose heat rises above 0
- **WHEN** the Calor row shows
- **THEN** the chip sits 10 px lower, still 2 px under the meters window

#### Scenario: Every peer reads the same raft
- **GIVEN** a host and a client beside a raft the host mended to 90 of 120
- **WHEN** both HUDs are drawn
- **THEN** both chips read "Balsa 90/120" with the same pips

### Requirement: Teammates show thirst
In co-op each teammate block SHALL show, under the health bar and inside the same cell, a thinner thirst bar (34×4, sharing one line with the health bar's 34×6) on the Sed ramp, filled from the teammate's thirst as this peer already receives it; no new state is sent. A sliver of thirst shows at least one pixel, and a dead teammate shows no thirst bar. The block is 104×20: the teammate's colour and name on its first line, the bars and the state word on its second. With exactly 1 player, offline, there is no teammate list and so no thirst bar.

#### Scenario: A thirsty teammate
- **GIVEN** a host and a client, the client's thirst at 35
- **WHEN** the host's HUD is drawn
- **THEN** the client's block shows the thirst bar about a third full under the health bar

#### Scenario: A dead teammate
- **GIVEN** a co-op run with Papo dead
- **WHEN** a teammate's HUD is drawn
- **THEN** Papo's block reads "Muerto" and shows no thirst bar

#### Scenario: Solo has none
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is drawn
- **THEN** no teammate list and no thirst bar show

## ADDED Requirements

### Requirement: Top window closes up
The top window SHALL hold the clock's line and the journey's as one piece, and be only as tall as the lines on show: 26 px with both, 16 px while a sign note or a paper card takes the journey's place, so what covers the rows never lies over a half-empty window. The same for 1 player, offline.

#### Scenario: A note closes it up, solo
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** they open the hut note, and then close it
- **THEN** the top window is 16 px tall with the clock's line alone while the note is open, clear of the note, and 26 px tall with both lines again after
