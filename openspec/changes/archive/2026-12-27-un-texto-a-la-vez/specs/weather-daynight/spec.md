## MODIFIED Requirements

### Requirement: Squall forecast
A squall SHALL be forecast before its horizon line. When the pressure is within the data's forecast lead (90 s) of breaking at its current pace, the sky's forecast flag goes up and `weather_forecast` is emitted once; the flag stays up through the warning and goes down when the squall starts. On every peer, when the flag goes up, that peer's own player, if standing, says one of the data's handwritten lines (4 to 10, Spanish with English beside, in Cuban voice) in a bubble only that peer sees, in the session's language and never the same line twice running (those that are not true under a norte, or only true under one, wait for their sky: "A squall over a norte"); a peer whose player cannot speak (downed, in a last stand, dead) reads the short hint on the notice row instead. A quiet rumble plays once. While the flag is up, the weather is clear and no countdown holds the window (ui-shell "A countdown is never covered"), the HUD's weather window reads the hint ("Viene agua" / "Rain coming"); once the squall falls it reads the squall's name, by the same rule. Nothing is said while a screen covers the run. The rumble is heard at once, but the words wait while somebody is talking to that player or another bubble is over them, and go unsaid once the forecast is over (ui-shell "Your own head waits its turn"). The forecast is drawing and sound only: it changes no meter and nothing in the simulation. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

#### Scenario: Solo feels it coming
- **GIVEN** one offline player in open sky, with no bubble and no weather window
- **WHEN** the pressure comes within 90 s of breaking
- **THEN** the player says one of the lines, the rumble plays once, the weather window reads "Viene agua", there is no horizon line yet and no meter changed; 90 s later the horizon line shows

#### Scenario: The hint ends with the rain
- **GIVEN** a forecast
- **WHEN** the squall starts
- **THEN** the forecast is over and the weather window reads "Turbonada"

#### Scenario: English
- **GIVEN** a session in English
- **WHEN** the forecast begins
- **THEN** the player says the English line

#### Scenario: A downed player
- **GIVEN** one offline player who is downed
- **WHEN** the forecast begins
- **THEN** no bubble shows, the rumble still plays and the hint still reads

#### Scenario: Not the same line twice
- **GIVEN** four forecasts in one run
- **WHEN** the same player speaks at each
- **THEN** no line follows itself

#### Scenario: Solo, in the middle of a talk
- **GIVEN** one offline player with a talk open
- **WHEN** the forecast begins, and they close the talk 20 s later
- **THEN** the rumble plays as it begins, no bubble shows over the talk, and the line is said once it closes

### Requirement: Telling the norte
When the norte level on the sky a peer holds rises, that peer's own player, if standing, SHALL say the new level's handwritten line (one per level, Spanish with English beside, in Cuban voice: level 1 says clouds are coming, level 2 that the sky has closed and no water comes from the sun; a level that comes by night may have a line of its own, and level 2's has: it speaks of the moon and of tomorrow's still, and never of a sun that is not up) in a bubble only that peer sees, in the session's language; a peer whose player cannot speak (downed, in a last stand, dead) reads the level's short hint on the notice row instead. A far rumble plays once per rise, at once. The words wait while somebody is talking to that player or another bubble is over them, or while their screen is covered (ui-shell "The sky's words wait for open eyes"), and those of the first two levels, which tell of its clouds, wait for the rain to stop as well ("No clouds on their way under a downpour"); what still waits when the player leaves the island goes unsaid; a higher level that comes meanwhile is said in their place. A fall (a new island) says nothing. While a level holds and the weather is clear with no squall forecast, the HUD's weather window reads the level's hint ("Mar picado", "Norte nublado", "Norte duro" / "Choppy sea", "Overcast norte", "Hard norte"); a countdown (ui-shell "A countdown is never covered"), a squall's name, the squall forecast's hint and the last tide's word come first. Nothing is said while a screen covers the run. Telling is drawing and sound only. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

#### Scenario: Solo hears the sea build
- **GIVEN** one offline player whose island's norte level goes from 0 to 1
- **WHEN** the HUD reads the sky
- **THEN** the player says level 1's line once, the rumble plays once, the weather window reads "Mar picado" and no meter changed

#### Scenario: A downed player
- **GIVEN** a solo player who is downed
- **WHEN** the level rises
- **THEN** no bubble shows, the rumble plays and the notice row reads the level's hint

#### Scenario: Solo, the sky closes at night
- **GIVEN** one offline player at 22:00
- **WHEN** the level goes from 1 to 2
- **THEN** the player says a line about the moon or the stars and tomorrow's still, and nothing about the sun

#### Scenario: Solo, in a downpour
- **GIVEN** one offline player under a squall
- **WHEN** the level goes from 1 to 2, and the rain stops a minute later
- **THEN** the rumble plays as the level rises, and the line is said when the rain has stopped

### Requirement: The king tide
On about one run in four, decided by the run seed, the sandbar SHALL be under a king tide for the party's stay: each day from midday to dusk (half of the day) every sand cell more than one tile from a palm, the hut, the bench, the raft's site, the chest, a drinking spot or a tide pool SHALL be shallow water on every peer, and the low tide SHALL not uncover the shore in that time. As it comes in, what lies on the flooded sand (pick-ups, a pit's stash) SHALL wash away, except what floats (a tied bundle, a cooler), which stays where it lies. Each player ashore SHALL hear it coming once before each king tide, after any screen that is over the run, in words that are true at midday: the first time on an island the full moon was last night, and from the second on the tide comes again (`marea_viva_again`), with no word of last night. Any other island and any other run SHALL be unchanged.

#### Scenario: A lone player keeps their things by the palms
- **GIVEN** one offline player on a king-tide run on the sandbar, with a rope left on open sand and another by a palm
- **WHEN** the king tide comes in at midday
- **THEN** the open sand is water, the rope on it is gone and the rope by the palm is still there

#### Scenario: The sand comes back
- **GIVEN** the same island under the king tide
- **WHEN** dusk comes
- **THEN** the ground is as it was built

#### Scenario: Solo, the moon was last night
- **GIVEN** one offline player on that island, late in the morning
- **WHEN** the king tide is about to come in
- **THEN** they say that the moon was full last night and that what is loose on the sand goes up by the palms

#### Scenario: Solo, already at sea
- **GIVEN** the same player on a raft that left the sandbar before midday
- **WHEN** the king tide is about to come in there
- **THEN** they say nothing of it

#### Scenario: Solo, the second day of it
- **GIVEN** the same player, still on that island the next morning
- **WHEN** the king tide is about to come in again
- **THEN** they say that it comes again, that things go up by the palms, and nothing of last night's moon
