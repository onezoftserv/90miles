## MODIFIED Requirements

### Requirement: The Músico's songs
The three songs SHALL be data rows named after styles (son at 30, guaguancó at 60, bolero at 100), never a real song. When the Músico uses an instrument (the maracas) the host SHALL start the best song his Sabor opens and take that song's threshold from the meter; below 30, or while a song plays, the maracas do only what they do for anyone: 8 Ánimo to the one who plays and to every living player within 5 tiles, a use spent, and the noise a patrol hears. While a song lasts (45 s the son, 60 s the others) every living player within 8 tiles of him, himself included, and every rider of the crossing he rides SHALL gain its Ánimo each second (0.2, 0.2, 0.3), the bolero's energy (0.3 a second), and work the bench, build sites and mends at the song's factor (1.25 for the guaguancó and the bolero). Solo alternative: with exactly one player the song's gifts land on the Músico himself.

#### Scenario: Solo, the maracas start the son
- **GIVEN** exactly one offline player, a Músico, with Sabor 36 and Ánimo 40, carrying maracas
- **WHEN** he plays them
- **THEN** the son plays, his Sabor is 6, and 5 s later his Ánimo is above where the maracas left it

#### Scenario: The guaguancó speeds the work
- **GIVEN** a Músico (who works at 0.9) with Sabor 60 and a recipe of 100 s
- **WHEN** he plays, and then works the recipe
- **THEN** it takes him 88.9 s instead of 111.1 s while the guaguancó lasts, and 111.1 s again once it ends

#### Scenario: One song at a time
- **GIVEN** a Músico whose son is playing, with Sabor 100
- **WHEN** he plays the maracas again
- **THEN** no new song starts and his Sabor is still 100

#### Scenario: The maracas in anybody's hands
- **GIVEN** a party of three with Ánimo 40, a Pescador with the maracas, one teammate 4 tiles from him and one 7 tiles away
- **WHEN** he plays them
- **THEN** he and the near one have 48 and the far one 40; alone he has 48

### Requirement: A background's manía
Each background SHALL have exactly one mild drawback in its data. A meter manía (`meter_drain_per_min`) takes that many extra points a real minute from the named meter while the player is on an island and standing (not down, captive, taken or dead); the host applies it. It is wear, not an effort: the energy it takes does not end a breather or start its wait again ("Catching your breath"). A meter manía bound to dry land (`drain_away_from_water_tiles` above 0) takes nothing while a water cell (deep, shallows or brackish) lies within that many tiles of the player's cell, their own cell included; the host looks again every 0.5 s, so a tide that comes in or goes out counts. The Pescador's is bound to 3 tiles. A work manía (a BUILD_SPEED or REPAIR_SPEED modifier below 1) makes that player's bench and building work, or their raft mends and every other repair (escape-routes "A repair goes at the mender's pace"), take longer by that factor. A manía that takes Ánimo SHALL take it as slowly as the rest of the Ánimo is lost by whoever carries something that slows it (*Foto de la familia*, 30%). A player with no background has none. The manía applies to a lone offline player as to anyone; it needs no teammate.

#### Scenario: A solo Mecánico sweats
- **GIVEN** one offline Mecánico standing on an island
- **WHEN** 60 s pass
- **THEN** they have lost 0.6 more thirst than a player with no background would

#### Scenario: A Médico mends slower, and only mends
- **GIVEN** a Médico and the 10 s mend and the 20 s rope twist
- **WHEN** their times are read
- **THEN** the mend takes 13.3 s and the twist 20 s

#### Scenario: The Pescador by the water
- **GIVEN** one offline Pescador on an island
- **WHEN** 60 s pass with water 2 tiles away, 60 s standing in the shallows, then 60 s with no water within 3 tiles
- **THEN** his Ánimo is unchanged after the first two minutes and 0.5 lower after the third

#### Scenario: Solo, the Ex-militar catches his breath
- **GIVEN** one offline Ex-militar on an island with energy 0, whose manía takes 1 energy a minute
- **WHEN** he stands still for 30 s
- **THEN** he has about 12 energy, half a point less than a Pescador would, and the breather goes on

#### Scenario: Solo, the photo in a Pescador's bag
- **GIVEN** one offline Pescador with *Foto de la familia*, no water within 3 tiles
- **WHEN** 60 s pass
- **THEN** his manía has taken 0.35 Ánimo instead of 0.5
