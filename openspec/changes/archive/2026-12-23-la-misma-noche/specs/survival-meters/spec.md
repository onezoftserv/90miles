## MODIFIED Requirements

### Requirement: A day in the family's bed
A player SHALL be able to lie down in a bed (`docs/ISLANDS.md` §7, the family house: "a bed (costs a day, restores everything)") by holding interact on it for 1 s, at any hour, while they are alive, on their feet, free and on the island. The host lies them down unless the island's hurricane is warned or blowing (they read "Esa cama, pa' cuando pase el ciclón."; "That bed is for after the hurricane.", which holds while it blows too, when the rest button does lie them down under that roof), a raid is warned or marching or a patrol's squad is out (the night's line), or their thirst is empty (the night's line). Any number of players MAY lie in the same bed. A player in the bed sleeps until they have slept a whole day in it: `day_s` (720) seconds of the island's clock, the same hour the next day. The host counts those seconds, and they add up over the stay when the player gets up and lies down again. While a player lies in a bed, their thirst and hunger SHALL not fall and an empty thirst or hunger SHALL do them no harm; the other meters run as they would, and energy comes back as in a night's sleep (`sleep_energy_per_s`). A player in the bed wakes at once on their own press or intent, on a hit, and with every other sleeper when a raid is warned or a patrol's squad lands. Neither dawn, nor dusk, nor a fire going out, nor an empty meter gets them up. When a player has slept the whole day, the host SHALL get them up and restore them: health to their maximum health, thirst, hunger and energy to full, morale to its ceiling, heat to 0, no sunstroke, no wetness, and no status or course on their body (bleeding, burning, poison, paralysis, slowness, stings, sunburn, visions, soaking, the raw-water sickness and any harm still to come from what they ate or drank); they read "Dormiste un día entero en la cama de la familia. Te levantas nuevecito." ("You slept a whole day in the family's bed. You get up good as new."), and the count starts again from 0. The maximum health, the morale ceiling and its luto, keepsakes, promises and items are not changed. A player who gets up before the day is out keeps the energy they slept back and is restored in nothing else yet. A rule that speaks of the party holds for a party of one: a lone player sleeps the day in the bed alone.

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
- **THEN** they stay up and read "Esa cama, pa' cuando pase el ciclón."; the same holds while it blows, and after it has passed the same hold lies them down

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

### Requirement: What a night's sleep pays is said
The hint to lie down SHALL say how much energy doing it now gives, in whole points rounded down: what is missing, or what the hours left of the night (or of the siesta) have time for, or with no roof overhead what the last fire in reach has left to burn; and nothing when there is none to gain. The host tells every client the tens of seconds of wood each fire has left, rounded down, so a client's number is what the host's own would be or a few points under it, never over; with less than ten seconds left it offers none. The wait for the dark promises no number, since nobody knows when the sky will clear. Over closed eyes the energy bar shows it filling (ui-shell "Eyes closed"); once the energy of a sleeper or a siesta has nothing left to gain one line says so: it is full, or held down by an empty stomach. The line does not send them off: health and the night go on. Dawn says how many hours were slept when it was less than a whole night's sleep, or that it was hardly any when it was less than one. Hours in that line are the game's (30 s each) and round down; each peer SHALL know its own player's: the host tells it when the player lies down, gets up or joins, and the clock adds the rest. With exactly one player, offline, all of this is the same.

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

#### Scenario: Two friends by the same fire
- **GIVEN** a host and a client with energy 0 at night, by a fire with 70 s of wood left
- **WHEN** both read the hint
- **THEN** both read "[R] Acostarte a dormir (+49 de energía)"

## ADDED Requirements

### Requirement: No wait for the dark with a hurricane on its way
While the island's hurricane is warned and does not blow yet, the wait for the dark SHALL be refused, and a wait under way SHALL end, with a line of its own: "Con el ciclón en camino nadie se echa a esperar la noche." ("Nobody lies around waiting for dark with a hurricane on the way."). The siesta, the night's sleep and, once it blows, waiting it out under a roof stay as they are. With exactly 1 player, offline, the same.

#### Scenario: Solo, the warning comes
- **GIVEN** one offline player waiting for the dark in shade
- **WHEN** the island's hurricane is warned
- **THEN** they are on their feet and read "Con el ciclón en camino nadie se echa a esperar la noche."
