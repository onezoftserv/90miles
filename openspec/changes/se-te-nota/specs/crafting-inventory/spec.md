## ADDED Requirements

### Requirement: The hotel's towel
The hotel SHALL lend seven towels, one on each lounge chair but Doreen's: a pick-up like its other things ("The hotel" of `island-generation`), taken with one press, that leaves the lounge chair bare. A towel (`toalla`, weight 0.3, worth 1 to a trader, as a rag is) is worn on the body, over the shoulder, where it takes off what is worn there; worn, it hides one big thing from whoever minds a guest ("What shows" of `npcs-dialogue`). Its first use, 2 s, spends nothing and dries whoever is soaked at once; it asks that they are soaked and that no squall is on, and when either fails the use button puts the towel on or takes it off, as with any worn thing ("Which use the button picks" of `inventory-hud`). It is one of the things that go back when a player is walked out, and off the island it is a towel. With exactly 1 player, offline, the same.

#### Scenario: Solo, dry in a moment
- **GIVEN** one offline player who came out of the pool soaked and has a towel
- **WHEN** they use it, and then use it again
- **THEN** first they are no longer soaked, and then they have the towel on

#### Scenario: Solo, in the rain
- **GIVEN** the same player in a squall
- **WHEN** they use it
- **THEN** they put it on, and stay as wet as they were

### Requirement: Bread with something
The game SHALL know `pan_con_algo`: food, 15 hunger, weight 0.3, that spoils in 20 minutes as bread does, eaten in one press like any food. It comes from Migdalia alone. With exactly 1 player, offline, the same.

#### Scenario: Solo, for the road
- **GIVEN** one offline player at sea with a bread with something and hunger 40
- **WHEN** they eat it
- **THEN** their hunger is 55 and their energy rises as after any meal
