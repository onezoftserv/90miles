## MODIFIED Requirements

### Requirement: Energy
Energy SHALL drain per activity (swim 3/s, run 0.5/s, and work on a build at its work cost: 1/s on a raft stage, crafting-inventory "Work costs") and SHALL come back second by second while the player lies down (0.7/s asleep at night or in a bed, 0.4/s in a siesta or waiting: "Sleeping the night", "A day in the family's bed", "La siesta", "Waiting for the dark"), +10 per meal (anything that restores hunger) and by a breather ("Catching your breath"). It does not regenerate otherwise. What a rest gave stays, however short it was and whatever ended it, and no rest takes it past what the body can hold (100, or 50 on an empty stomach). At 0 the player can only crawl, and works a build that costs energy at its slow-work factor (raft: a quarter speed), paying only its thirst. (`docs/GAME_DESIGN.md` §4 "building 1/s" is the raft's work cost.)

#### Scenario: Running out of energy
- GIVEN a player on land with energy 5
- WHEN they run for 10 s
- THEN energy is 0 and they can only crawl

#### Scenario: A meal
- **GIVEN** a player with energy 40 and hunger 50
- **WHEN** they eat food that restores 20 hunger
- **THEN** hunger is 70 and energy is 50

#### Scenario: A night's sleep
- **GIVEN** a player with energy 20
- **WHEN** they sleep three hours of the night (90 s) in shelter
- **THEN** energy is 83

#### Scenario: A raft stage
- **GIVEN** a solo player with energy 100 at a raft site whose first stage's inputs are in
- **WHEN** they hold interact on it for its 30 s
- **THEN** energy is 70

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell with a roof overhead (the layout's hut cells, or any roof the terrain has: the freighter's rooms), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, when they carry what feeds a fire and the last lit fires in reach turn low with no roof overhead (once each time they lie down), and with every other sleeper when a raid is warned or a patrol squad lands. While a player sleeps the host SHALL give them `sleep_energy_per_s` (0.7) energy per second of the clock, 21 an hour, never past the starving cap: an empty bar is full in under five hours, which one small fire burns. The energy is theirs as it comes: a sleeper who gets up, is woken or runs out of fire keeps it, and dawn pays nothing on top. When the night phase ends every sleeper gets up and reads whether they slept it through (at least `full_night_s`, 150 s) or how many hours they slept. The health of "Food turns into health" comes second by second as well, and waits for no dawn. Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

#### Scenario: Solo full night
- **GIVEN** one offline player with energy 0 asleep by a lit fire for 150 s of the night
- **WHEN** dawn begins
- **THEN** they get up, energy is 100 and they read "Amaneció. Dormiste la noche entera."

#### Scenario: Solo, to bed at half past two
- **GIVEN** one offline player with energy 0 who lights a small fire and lies down at 02:30
- **WHEN** dawn begins
- **THEN** they get up with energy 73 and read "Amaneció. Dormiste 3 h: algo es algo."

#### Scenario: Solo, up before dawn
- **GIVEN** one offline player with energy 20 asleep by a lit fire for 30 s
- **WHEN** they press a key
- **THEN** they get up with energy 41

#### Scenario: Solo, on an empty stomach
- **GIVEN** one offline player with energy 45 and hunger 0
- **WHEN** they sleep 30 s by a lit fire
- **THEN** energy is 50

#### Scenario: No bed
- **GIVEN** one offline player at night 6 tiles from the only lit fire, not under a roof
- **WHEN** they press rest
- **THEN** they stay up and read "Sin candela ni techo no se duerme. La fogatica lleva 2 madera, 1 yesca."; on a hut cell the same press lies them down

#### Scenario: The fire dies
- **GIVEN** one offline player asleep by a fire, not under a roof
- **WHEN** the fire goes out
- **THEN** they wake and read "Se apagó la candela y te despertaste."

#### Scenario: A raid wakes the sleeper
- **GIVEN** one offline player asleep by a fire
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read "¡Arriba to' el mundo, que viene algo!", and cannot lie down again until the raid is over

#### Scenario: Solo, woken to feed the fire
- **GIVEN** one offline player asleep beside a small fire, not under a roof, with one driftwood in the bag
- **WHEN** the fire starts to burn low
- **THEN** they wake while it is still lit and read "La candela se apaga. Échale leña y sigue durmiendo." with the energy of the hours slept already theirs; if they feed it and lie down again, they sleep on to dawn

#### Scenario: Solo, a cabin for a bed
- **GIVEN** one offline player at night in a room of the freighter with no fire near
- **WHEN** they press rest
- **THEN** they lie down; out on the reef's sand the same press is refused for want of fire or roof

### Requirement: A day in the family's bed
A player SHALL be able to lie down in a bed (`docs/ISLANDS.md` §7, the family house: "a bed (costs a day, restores everything)") by holding interact on it for 1 s, at any hour, while they are alive, on their feet, free and on the island. The host lies them down unless the island's hurricane is warned or blowing (they read "Con el ciclón encima no se acuesta nadie."; "Nobody lies down with the hurricane on top of us."), a raid is warned or marching or a patrol's squad is out (the night's line), or their thirst is empty (the night's line). Any number of players MAY lie in the same bed. A player in the bed sleeps until they have slept a whole day in it: `day_s` (720) seconds of the island's clock, the same hour the next day. The host counts those seconds, and they add up over the stay when the player gets up and lies down again. While a player lies in a bed, their thirst and hunger SHALL not fall and an empty thirst or hunger SHALL do them no harm; the other meters run as they would, and energy comes back as in a night's sleep (`sleep_energy_per_s`). A player in the bed wakes at once on their own press or intent, on a hit, and with every other sleeper when a raid is warned or a patrol's squad lands. Neither dawn, nor dusk, nor a fire going out, nor an empty meter gets them up. When a player has slept the whole day, the host SHALL get them up and restore them: health to their maximum health, thirst, hunger and energy to full, morale to its ceiling, heat to 0, no sunstroke, no wetness, and no status or course on their body (bleeding, burning, poison, paralysis, slowness, stings, sunburn, visions, soaking, the raw-water sickness and any harm still to come from what they ate or drank); they read "Dormiste un día entero en la cama de la familia. Te levantas nuevecito." ("You slept a whole day in the family's bed. You get up good as new."), and the count starts again from 0. The maximum health, the morale ceiling and its luto, keepsakes, promises and items are not changed. A player who gets up before the day is out keeps the energy they slept back and is restored in nothing else yet. A rule that speaks of the party holds for a party of one: a lone player sleeps the day in the bed alone.

#### Scenario: Solo, a day in the bed
- **GIVEN** one offline player on the storm key after the hurricane has passed, with health 40 of 100, thirst 30, hunger 20, energy 10, bleeding and sunburnt
- **WHEN** they hold interact on the family's bed for 1 s and nothing wakes them
- **THEN** they lie in it, and when 720 s of the island's clock have passed they get up with health 100, thirst, hunger and energy full, no bleeding and no sunburn, and read "Dormiste un día entero en la cama de la familia. Te levantas nuevecito."

#### Scenario: Cared for through the day
- **GIVEN** one offline player with thirst 5 and hunger 0 lying in the family's bed
- **WHEN** 600 s of the clock pass
- **THEN** their thirst is still 5, their hunger 0, their health has not fallen, and they are still asleep

#### Scenario: Not with the hurricane on top of us
- **GIVEN** one offline player in the family's house while the hurricane is warned
- **WHEN** they hold interact on the bed for 1 s
- **THEN** they stay up and read "Con el ciclón encima no se acuesta nadie."; the same holds while it blows, and after it has passed the same hold lies them down

#### Scenario: Up before the day is out
- **GIVEN** one offline player who has slept 300 s of the clock in the bed
- **WHEN** they press a button
- **THEN** they get up with their energy full and nothing else restored; lying down again, they get up restored when 420 s more have passed

#### Scenario: Grief is not slept off
- **GIVEN** one offline player whose morale ceiling luto has lowered to 70 and whose maximum health is 90
- **WHEN** they have slept a whole day in the bed
- **THEN** their morale is 70 and their health 90, and the luto and the lower maximum stay

#### Scenario: A raid gets everyone up
- **GIVEN** one offline player asleep in the bed
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read the night's raid line, and cannot lie down again until the raid is over

### Requirement: A night at the dominoes table
When a player's *Jugar* use of the dominoes completes on the host (crafting-inventory "Dealing the dominoes"), the host SHALL seat a table round that player (the dealer) or tell the dealer why not, in this order: a game already at the table («Ya hay una partida en la mesa.»), the dealer in the water («En el agua no se juega dominó.»), a raid warned or marching or a patrol squad out («Con eso encima nadie se sienta a jugar.»), the dealer's thirst empty («Con esta sed no hay quien juegue.»), nobody to play with («Pa' jugar dominó hace falta con quién. Solo no se juega.»). A dealer who is not awake or cannot act is told nothing and nothing happens.

Who sits: the dealer, then every other player within 3 tiles of the dealer who can act (alive, on their feet, free, on the island), is awake (not in a siesta, asleep or in a bed), stands still at that moment (no move, run or held interact), is on land and whose thirst is not empty, nearest first, up to four players at the table. When no other player sits, the nearest companion travelling with the party within 3 tiles that is alive, not frightened and not fled takes the seat (the solo alternative: a lone player plays with a companion); with neither, nobody to play with. Every player seated reads «¡A lavar las fichas! La noche es de dominó.»

At the table a player's rest state is `DOMINO`: they stand still where they sat, and they count as asleep for the faster night, at the table's own pace (weather-daynight "The night goes faster while the party sleeps"). They are awake: the table gives no energy. Nobody leaves mid-game: the game SHALL end for the whole table, everyone at it getting up at once, when anyone at it moves, runs, holds interact or presses a key («Alguien se paró de la mesa. Se acabó la partida.»), loses health by a hit (the same line), runs out of thirst (the same line), has no lit fire within `sleep_fire_radius_tiles` (5) («Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»), or when a raid is warned or a patrol squad lands («¡Arriba to' el mundo, que viene algo!»). A companion who took the seat ends it the same way by dying, being frightened, fleeing, leaving the island or standing more than 5 tiles from where the game was dealt (the first line). The host counts the seconds of the night the table plays; a player at it gets none of the night's sleep counted.

When the night phase ends the game ends. If it was played at least `full_night_s` (150 s) of the night, every player at the table gets Ánimo to its ceiling (100, or the luto's ceiling for a player who carries a death) and reads «¡Amaneció jugando dominó! El ánimo por las nubes... y los ojos, por el piso.»; whoever slept before sitting down keeps the energy that sleep gave them. A shorter game gives nothing: «Amaneció con la partida a medias.»

At the dawn after a full game the host SHALL take, within 12 tiles of where the game was dealt, every loose food pick-up (an item with the food tag lying on the ground, all of its stack) and every food stack on an open bundle (a jaba spread open or a cooler with its lid up); a sealed bundle or closed cooler, lying or carried, the raft's locker, racks, pots and everything any player carries are left. Every player on the island reads «Mientras se jugaba, los cangrejos se dieron banquete con to' lo que quedó destapao.» when anything was taken, else «Los cangrejos rondaron la mesa to' la noche, pero no encontraron na' destapao.» A game that broke up, or a shorter game, takes nothing. Every number is data (`domino_tuning.tres`, the rest's tuning).

#### Scenario: Solo, a night with a companion
- **GIVEN** one offline player at 22:00 by a lit fire with Ánimo 40 and energy 30, a companion 2 tiles away, a raw fish lying 6 tiles away and a sealed jaba with food in their bag
- **WHEN** they use *Jugar* with the dominoes in hand and stay at the table until dawn
- **THEN** they sat with the companion, the night ran 6 times faster, at dawn their Ánimo is 100, their energy has not risen, the fish is gone, the jaba is untouched and they read the crabs' line

#### Scenario: Solo, nobody to play with
- **GIVEN** one offline player at night by a lit fire, with no companion
- **WHEN** they use *Jugar*
- **THEN** they stay on their feet and read «Pa' jugar dominó hace falta con quién. Solo no se juega.»

#### Scenario: Nobody leaves mid-game
- **GIVEN** two players at the table at night, the pace 6
- **WHEN** one of them walks off
- **THEN** both are on their feet, both read «Alguien se paró de la mesa. Se acabó la partida.», the pace is 1, and at dawn neither's Ánimo rises and nothing is taken

#### Scenario: The fire dies
- **GIVEN** one offline player at the table with a companion, the only lit fire 1 tile away
- **WHEN** the fire goes out
- **THEN** they are on their feet and read «Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»

#### Scenario: The companion leaves the table
- **GIVEN** one offline player at the table with a companion
- **WHEN** the companion stands 6 tiles from where the game was dealt
- **THEN** the player is on their feet and reads «Alguien se paró de la mesa. Se acabó la partida.»

#### Scenario: A short game
- **GIVEN** one offline player who sat at the table with a companion at 03:00 (90 s of the night left)
- **WHEN** dawn begins
- **THEN** they are on their feet, read «Amaneció con la partida a medias.», their Ánimo has not risen and nothing is taken

#### Scenario: Luto keeps its ceiling
- **GIVEN** one offline player whose Ánimo ceiling is 70 for a death they carry, at the table with a companion for the whole night
- **WHEN** dawn begins
- **THEN** their Ánimo is 70

#### Scenario: No sleep for the table
- **GIVEN** one offline player who slept 150 s of the night by a fire, then got up and sat at the table with a companion for 150 s
- **WHEN** dawn begins
- **THEN** their Ánimo is at its ceiling and their energy is what it was when they sat down

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built and a patrol boat would see it launch (the rule of the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. Lying there gives `siesta_energy_per_s` (0.4) energy per second, as a siesta does, and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds. It needs no teammate: one offline player waits alone. Outside the hours of siesta, wait and sleep, the refusal says when: before noon how long until the siesta, after it how long until night.

#### Scenario: Solo waits out the day
- **GIVEN** one offline player at 08:00 in shade with the raft built and a boat that would see it launch
- **WHEN** they press rest
- **THEN** the pace is 20 until night falls, and then they get up at the ordinary pace and read "Cayó la noche. ¡Pa' la balsa!"

#### Scenario: Solo, tired from the build
- **GIVEN** one offline player with energy 10 waiting for the dark
- **WHEN** 40 s of the day pass
- **THEN** energy is 26

#### Scenario: The sky clears the way
- **GIVEN** one offline player waiting for the dark
- **WHEN** a squall sends the patrol boats to port
- **THEN** they get up and read "Ya no hay quien te vea zarpar. ¡Arriba!"

#### Scenario: Nothing to wait for
- **GIVEN** one offline player at 08:00 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Todavía no: la siesta empieza en 4h."

#### Scenario: Too thirsty to wait
- **GIVEN** one offline player waiting for the dark
- **WHEN** their thirst comes down to 20
- **THEN** they get up, before the thirst costs any health

#### Scenario: Too late for a siesta
- **GIVEN** one offline player at 17:30 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Todavía no: se duerme de noche (en 3h)."

### Requirement: Waiting out the hurricane
While the island's hurricane blows, a player on a sheltered land cell (a roof, or a pit the sea has not reached) SHALL be able to lie down with the rest button and wait it out, as "Waiting for the dark" does: the same energy, every clock running. The siesta and the night's sleep come first in their hours. It ends when the storm passes (a siesta does too, a night's sleep goes on), when the sea takes the shelter, at thirst 20, or at a threat, a hit or their own press. One offline player waits alone.

#### Scenario: Solo rides it out
- **GIVEN** one offline player under the family's roof at 11:00 with the hurricane blowing
- **WHEN** they press rest
- **THEN** the pace is 20 until it passes, and then they get up at the ordinary pace with their health as it was

#### Scenario: Out in the wind
- **GIVEN** one offline player on the open dune with the hurricane blowing
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Aquí afuera el viento te lleva: busca un techo o un hueco."

#### Scenario: Still only warned
- **GIVEN** one offline player under the family's roof with the hurricane warned
- **WHEN** they press rest in the morning
- **THEN** they stay on their feet: there is a raft to tie down

#### Scenario: Three o'clock under the storm
- **GIVEN** one offline player in a siesta under a roof with the hurricane blowing
- **WHEN** the clock reaches 15:00
- **THEN** they stay down, now waiting it out

### Requirement: What a night's sleep pays is said
The hint to lie down SHALL say how much energy doing it now gives, in whole points rounded down: what is missing, or what the hours left of the night (or of the siesta) have time for, or with no roof overhead what the last fire in reach has left to burn; and nothing when there is none to gain. A client does not know a fire's seconds, only that it burns low, and then counts its whole last minute (`fire_low_s`, 60). The wait for the dark promises no number, since nobody knows when the sky will clear. Over closed eyes the energy bar shows it filling (ui-shell "Eyes closed"); once the energy of a sleeper or a siesta has nothing left to gain one line says so: it is full, or held down by an empty stomach. The line does not send them off: health and the night go on. Dawn says how many hours were slept when it was less than a whole night's sleep, or that it was hardly any when it was less than one. Hours in that line are the game's (30 s each) and round down; each peer SHALL know its own player's: the host tells it when the player lies down, gets up or joins, and the clock adds the rest. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, what lying down gives
- **GIVEN** one offline player with energy 40 by a lit fire at nightfall
- **WHEN** they stand there
- **THEN** the hint reads "[R] Acostarte a dormir (+60 de energía)"; with one hour of night left it reads "(+21 de energía)", and with energy 100 only "[R] Acostarte a dormir"

#### Scenario: Solo, a dying fire
- **GIVEN** one offline player with energy 0 at midnight, with no roof and a fire that has 30 s left
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (+21 de energía)", and they wake with 21 as the fire goes out

#### Scenario: Solo, nothing left to gain
- **GIVEN** one offline player asleep by a fire
- **WHEN** their energy reaches 100
- **THEN** the screen says "Pilas cargadas: energía completa" and they sleep on; on an empty stomach it stops at 50 and says "Con el estómago vacío no pasas de ahí"

#### Scenario: Short of a full night
- **GIVEN** one offline player who has slept 70 s of the night
- **WHEN** dawn begins
- **THEN** they read "Amaneció. Dormiste 2 h: algo es algo."

#### Scenario: A client's own count
- **GIVEN** a host and one client asleep by a fire
- **WHEN** the client's player gets up
- **THEN** the client knows the same seconds slept as the host counted
