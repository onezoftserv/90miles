## MODIFIED Requirements

### Requirement: Telling the player the watch has tightened
The first time a boat is in sight at a higher level, on a quiet pass (its own last call has been up for its reading time, it is not alerted, its people are not ashore, and no boat of the island has said in the last 20 s that all is quiet), its loudhailer SHALL call one of that level's lines (formal Spanish, an official notice): the plain one of `vigil_lines_es` or `vigil_lines_en`, or another way of `vigil_more_es` or `vigil_more_en` (The loudhailer in other words). Each says what the level brings: every line of the second level announces the search of the coast its sweep makes, and no line claims that every departure will be stopped. When a boat lands its squad for that sweep before the level has been called, it SHALL call the level's line in place of the sweep's own, so the search is announced before it and never after. Of several boats one calls a level: the next to come into sight at it SHALL wait until that call has been read and then call that it is the same («¡Lo mismo que dijo la otra lancha!», `vigil_echo_es` and `vigil_echo_en` of the patrol data), once an island, and only while that call is the other boat's last word and less than 15 s old; otherwise, and for any other boat, the level counts as called and nothing is said. The horizon chip SHALL show one lit pip per level under it, as the landing warning's pips. Both read only synced state and never change the simulation.

#### Scenario: The line and the pips
- **GIVEN** a solo player and a boat out of sight when the vigilance reaches 1
- **WHEN** the boat comes into sight, and later is on the horizon at level 2
- **THEN** a level 1 line is shown once when it comes into sight, and the horizon chip shows two lit pips

#### Scenario: The second level says the search
- **GIVEN** the shipped patrol boat
- **WHEN** the lines of its second level are read
- **THEN** the plain one says "Se procederá a registrar la costa.", the others tell of that search too, and none speaks of departures

#### Scenario: Solo, the call before it is read
- **GIVEN** a solo player reading a boat's call to halt
- **WHEN** the vigilance rises to 1 with the boat in sight
- **THEN** the halt stays up for its time, and the level's line is called once the boat is on its way again, 20 s after it said that all is quiet

#### Scenario: Solo, the search is announced before it
- **GIVEN** a solo player with a boat on its lap in sight as the vigilance reaches 2
- **WHEN** it docks for its sweep at once
- **THEN** its loudhailer calls a level 2 line, that the shore will be searched, and nothing announces a search once the squad is back

#### Scenario: Solo, two boats
- **GIVEN** a solo player in sight of two boats as the vigilance reaches 1, and later 2
- **WHEN** both have called
- **THEN** one called level 1's line and the other, right after it, that it is the same; and at level 2 one calls and the other says nothing

#### Scenario: Solo, the other boat comes a minute later
- **GIVEN** a solo player who read level 1's line from one boat a minute ago
- **WHEN** a second boat comes into sight at level 1
- **THEN** it says nothing, and the level counts as called

### Requirement: The guard busy at someone else's fire
While the squad of a boat that docked for someone else's signal fire (island-generation "Someone else's signal fire": the boat raised its alert for that fire's smoke) is out, from the dock (rowing in, searching, rowing out) until the dinghy has been back aboard for 20 s (data) with no squad ashore for that fire, the guard SHALL watch the point and not the sea: no boat of the island sees a launch at a point more than 12 tiles (data) from the fire, by day or by night, whatever "Launch in view" says. A launch within 12 tiles of the fire is seen as that rule says. It holds whether the fire still burns or not once the boat has docked for it, and ends once, 20 s after the last squad is back aboard, so that two boats at one fire never open and shut it by turns; a squad out for any other cause opens no window by this rule ("The guard drawn by your own fire" has its own for the players' smoke and noise). The launch prompt's warning, the objective row and the stay clock read the same rule. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie te ve zarpar.») and when it ends («En la lancha ya miran el mar otra vez: se acabó la distracción.»). A boat that docks while the line that told the player of the smoke is still on their screen SHALL have the two said as one, which keeps where the smoke is and that the fire is somebody else's («¡Humo pa'l norte! Una candela ajena, y la guardia ya va pa'llá. Mientras busca, nadie te ve zarpar.»). While a squall keeps the patrol in port or fog blinds it, neither is said ("Nobody watches the sea in a squall or in fog"). The soldiers ashore are not blinded: they see, chase and capture by their own rules, and the boat's own light and water rule are as they were. A fire still burning when the squad has gone is smoke again on the boat's next lap, as any fire is, and a new dock for it opens a new window. Solo: the lone player launches alone in the window by the same rule.

#### Scenario: Solo launch while they search the point
- **GIVEN** a 1-player run, offline, on the coast cay at 14:00 in calm weather, a built raft 40 tiles from the signal fire, and a patrol boat docked for the fire with its squad ashore
- **WHEN** the player asks to launch the raft
- **THEN** the launch is not seen and the raft route starts

#### Scenario: Too near the fire
- **GIVEN** the same run with the raft 8 tiles from the fire
- **WHEN** the player asks to launch
- **THEN** the launch is seen as "Launch in view" says

#### Scenario: The squad back aboard
- **GIVEN** the same run 20 s after the squad's dinghy is back aboard the boat
- **WHEN** the player asks to launch at 14:00
- **THEN** the launch is seen, and the player has read that the guard watches the sea again

#### Scenario: Another cause opens nothing
- **GIVEN** the same island with the signal fire burning and a boat docked for a launch it saw
- **WHEN** the player asks to launch 40 tiles from the signal fire
- **THEN** the launch is seen

#### Scenario: Solo, two boats at one fire
- **GIVEN** the same run with a second boat that docks for the fire 5 s after the first one's squad is back aboard
- **WHEN** the second squad searches and leaves
- **THEN** the player reads once that the guard comes and once that it watches the sea again, 20 s after the second squad is aboard
