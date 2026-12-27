## ADDED Requirements

### Requirement: Operativo nacional
With Operativo nacional every mangrove, reef, rocky key, lighthouse and storm key of the run SHALL have a patrol, with as many boats as that island gets when it has one today: the first two islands have theirs as always, but for the all-inclusive hotel. It is the exception to the chance and to the far chains of "Fade with distance" (`guardacostas-stealth`), and an island that had a patrol without the medida has the same boats with it. The lighthouse key's comes besides the launch of six o'clock. The half-built hotel (`hotel`) is a storm key and has its own. The shipwreck, the last bar, the buoy, the all-inclusive hotel of island 2 (`veintiseis_palmas`, "What a face leaves out" of `island-generation`) and the secret cay SHALL have none, as without it, nor anything of "The day's fuel"; on landing on the shipwreck or on the last island the row SHALL say why, once each. Everything else about a patrol is as it is: its light at night, its squad, its vigilance, its rest after a capture, its port in a squall, a boat more for each two players; but where the island has its patrol only by this medida the party SHALL add one boat at the most, whatever its size.

A party that is let go SHALL never be carried on: it is set down on the island where it was caught, or on the one it had left, as in a daily ("Release at the next island" of `guardacostas-stealth`), whoever let it go. The line in which Caridad says that a pupil of hers turns the searchlight off in front of her cay SHALL have another in its place, for there the light comes by.

It does not go with Temporada ciclónica, whose squalls keep the boats in port, nor with Ya tienes expediente, which has the same answer (hide). With exactly 1 player, offline, each island has its base count.

#### Scenario: Solo, the third island
- **GIVEN** one offline player with Operativo nacional who lands on a reef that would have no patrol
- **WHEN** the island is set up
- **THEN** it has one or two patrol boats, and by day the raft's launch would be seen

#### Scenario: Solo, the same boats as before
- **GIVEN** 1,000 run numbers and every island of them that has a patrol without the medida
- **WHEN** each is set up with it
- **THEN** each has the same number of boats, and nothing else of the island moved

#### Scenario: Solo, on the shipwreck
- **GIVEN** one offline player who lands on the shipwreck at noon with the medida
- **WHEN** the row has its turn
- **THEN** it says "Aquí no hay lancha: el combustible no da pa' tan lejos.", no launch of theirs is seen, and the strip has no mark

#### Scenario: Solo, every island a way round
- **GIVEN** 400 islands of each family that has a patrol with the medida, each variant among them
- **WHEN** their boats look for a way round
- **THEN** every one finds it, so no boat that cannot come forbids a launch

#### Scenario: Solo, let go
- **GIVEN** one offline Médico with 65 Ánimo, caught on island 4
- **WHEN** Rodríguez lets them go
- **THEN** they stand on island 4 with what they had, and he has said that the fuel is rationed

#### Scenario: Four players
- **GIVEN** four players on a rocky key with the medida
- **WHEN** it is set up
- **THEN** it has the boats it rolled and one more if it would have had none without the medida, two more if it would, on one loop

### Requirement: The day's fuel
On an island with a patrol, once each day, by daylight, its boats SHALL run out of fuel. The hour is a pure function of the run's number and the day, on a half hour between 10:00 and 15:00, and on the run's first day between 16:00 and 18:00 (data), the same on every peer and every island, asked of nobody and written nowhere. For the 20 seconds before it (data) the boats' engines cough, heard and seen. From it, for 60 seconds of the clock's day (two hours; data), every boat of the island is dry:

- A boat in sight stops where it is, lies there with its light off and does not move, seen from its side with its crew on deck and none of them keeping watch; in the last 3 seconds (data) they clap. One on the horizon goes back, and one that is away stays away. Each says so over its loudspeaker if it is in sight.
- No boat sees anything: no swimmer, no smoke, no flare, no noise and no launch, of any vessel, from any place on the island ("Launch in view" of `guardacostas-stealth`). A chase or an alert ends there, with nobody caught.
- A boat whose squad is out stays docked, with no light and no eyes: its dinghy rows in or out, its squad searches, catches and leaves as ever, and only then is the boat dry. Whoever was hauled aboard before the hour is taken as ever. One that had stopped for a swim goes on with it, and its crew sees nobody.
- The clock of the stay holds, as while one waits for the dark, so neither the vigilance nor the norte comes nearer; whoever tells the boats' times tells none, and no row says that they watch the sea again before the fuel comes. A squad that came for a smoke and is back aboard by then has it said once, for both.
- With friends still ashore and out of reach of the raft, the first press of a launch warns with their names, and a second one within 6 seconds launches; alone, or with everybody there, the first press launches.
- The row of the goal says to go ("Objective waits for the dark" of `ui-shell`), and whoever lies waiting for the dark gets up ("Waiting for the dark" of `survival-meters`). A siesta taken with the raft built and a boat that would see it launch ends the same way.

When the time is over the fuel comes: every boat goes on from where it was, first back to its lap if it was off it. In a squall, a hurricane or a stand-off the boats are in port, the hour passes all the same, and nothing is said. A boat that only passes by, at six, is not of this. The seconds are the clock's, so an hour slept through is an hour lost. With exactly 1 player, offline, the same.

#### Scenario: Solo, gone at eleven
- **GIVEN** one offline player on island 3 with the raft mended, on a day whose hour is 11:00
- **WHEN** they launch at 11:10
- **THEN** nobody sees it, the first press launches, and the crossing is as any other

#### Scenario: Solo, the race of the first day
- **GIVEN** 1,000 run numbers
- **WHEN** the hour of the first day of each is asked, and of the nine after it
- **THEN** the first is between 16:00 and 18:00 and the others between 10:00 and 15:00, all of them on a half hour

#### Scenario: Solo, too late
- **GIVEN** the player of island 3, who gets to the raft at 13:05
- **WHEN** they press
- **THEN** the boats have fuel again, and it is the warning of a launch that would be seen

#### Scenario: Solo, in the water
- **GIVEN** one offline swimmer with a boat after them, 3 tiles behind
- **WHEN** it runs dry
- **THEN** it stops there, the chase is over, the row says "Se quedaron sin combustible a mitad de carrera. Diles adiós.", and it does not spot them again until the fuel comes

#### Scenario: Solo, lying in the shade
- **GIVEN** one offline player who lies waiting for the dark from 09:00, on a day whose hour is 13:00
- **WHEN** the clock gets there
- **THEN** they are on their feet at the ordinary pace, with 60 seconds before them, and the row says "Se les apagó el motor. ¡Pa' la balsa!"

#### Scenario: Solo, lying down at noon
- **GIVEN** one offline player with the raft built who lies down at 12:10, on a day whose hour is 13:00
- **WHEN** the clock gets there
- **THEN** they are on their feet with 60 seconds before them; with no raft built they sleep on

#### Scenario: Solo, a squad on the sand
- **GIVEN** one offline player whom a squad is looking for as the hour comes
- **WHEN** they launch out of its sight
- **THEN** the launch is not seen by the boat, and a soldier who gets to them before it catches them as ever

#### Scenario: One at sea
- **GIVEN** two friends, one on a crossing and one still on the island
- **WHEN** the hour comes
- **THEN** the boats of the island stop and the one ashore reads it; the one at sea reads nothing, and their crossing and its cutter are what they were

#### Scenario: Whoever comes in halfway
- **GIVEN** a party on island 3 with the boats dry for 30 s
- **WHEN** a friend joins
- **THEN** their screen has the boats stopped and the same 30 s left, with nothing sent for it; one who joins at nine in the morning reads that day's hour after the name of the medida

#### Scenario: The one who is missing
- **GIVEN** two friends on an island with the boats dry, one at the raft and one across it
- **WHEN** the one at the raft presses to launch
- **THEN** the row says the other is missing, and nothing sails until a second press; alone, the first one launches

### Requirement: The hour is told
On an island with a patrol the day's hour SHALL be told beforehand. At dawn, on landing by day before it, and to whoever comes in by day before it, on their own screen after what is in force, the notice row SHALL say it once in the loudspeaker's formal words, one of three ways that take turns, with the hour in words; and the strip of the day SHALL have a small mark under it, a fuel drum, from that hour to when the fuel comes, on every island with a patrol, before and after it. While the raft is built, a boat would see it launch and the hour is still to come, the row of the goal SHALL read how long until it («Zarpa en 2h: la lancha se queda seca») in place of "Espera la noche pa' zarpar", and the hint under the raft's prompt SHALL say to leave then; while the boats are dry it SHALL read to go and how long until the fuel comes; both of them have the game's can of fuel in the place of the row's flag. After it, the night's words are back. As the boats stop, and as they start again, the row SHALL say it once; the cough and the clapping are sounds from where the boats are, written for whoever has sounds in writing. The first time in a run that a boat runs dry in sight of a player, their libreta gains a line. A patrol boat never seen before SHALL not be seen for the first time while it is dry: what the player says then is that by day it watches the water. With exactly 1 player, offline, the same; with more, the row says to each what fits them.

#### Scenario: Solo, the first dawn
- **GIVEN** one offline player who starts a run with the medida on a day whose hour is 16:30
- **WHEN** what is in force has been said
- **THEN** the row says "Altavoz: «El combustible de hoy alcanza hasta las 4 y media. Disculpe las molestias.»", and the strip has its mark there

#### Scenario: Solo, the raft ready early
- **GIVEN** the same player at 14:30 with the raft built
- **WHEN** they read the goal
- **THEN** it says "Zarpa en 2h: la lancha se queda seca"

#### Scenario: Solo, the first boat of their life
- **GIVEN** one offline player whose album has no patrol boat, on a beach with one 6 tiles away and dry
- **WHEN** they look at it until the fuel comes
- **THEN** they say nothing of it while it is dry, and "La lancha. De día vigila el agua: ni nades ni hagas humo." afterwards

#### Scenario: Solo, landing in the afternoon
- **GIVEN** one offline player who lands on a reef at 15:30, after the day's hour
- **WHEN** the raft is mended
- **THEN** the loudspeaker said nothing, the mark is behind them, and the goal says to wait for the night

#### Scenario: Solo, in English at one o'clock
- **GIVEN** one offline player in English on a day whose hour is 13:00
- **WHEN** they land at noon
- **THEN** the row says "Loudspeaker: \"Today's fuel lasts until 1. We apologize for the inconvenience.\"", or one of its other two ways
