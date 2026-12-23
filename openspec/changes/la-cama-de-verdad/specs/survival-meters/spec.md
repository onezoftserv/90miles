## MODIFIED Requirements

### Requirement: A day in the family's bed
A player SHALL be able to lie down in a bed (`docs/ISLANDS.md` §7, the family house: "a bed (costs a day, restores everything)") by holding interact on it for 1 s, at any hour, while they are alive, on their feet, free and on the island. The host lies them down unless the island's hurricane is warned or blowing (they read "Esa cama, pa' cuando pase el ciclón."; "That bed is for after the hurricane.", which holds while it blows too, when the rest button does lie them down under that roof), a raid is warned or marching or a patrol's squad is out (the night's line), or their thirst is empty (the night's line). Any number of players MAY lie in the same bed. A player in the bed sleeps until they have slept a whole day in it: `day_s` (720) seconds of the island's clock, the same hour the next day. The host counts those seconds, and they add up over the stay when the player gets up and lies down again. While a player lies in a bed, their thirst and hunger SHALL not fall and an empty thirst or hunger SHALL do them no harm; the other meters run as they would, and energy comes back as in a night's sleep (`sleep_energy_per_s`). A player in the bed wakes at once on their own press or intent (the hold that lay them down is no press until the button has come up), on a hit, and with every other sleeper when a raid is warned or a patrol's squad lands. Neither dawn, nor dusk, nor a fire going out, nor an empty meter gets them up. When a player has slept the whole day, the host SHALL get them up and restore them: health to their maximum health, thirst, hunger and energy to full, morale to its ceiling, heat to 0, no sunstroke, no wetness, and no status or course on their body (bleeding, burning, poison, paralysis, slowness, stings, sunburn, visions, soaking, the raw-water sickness and any harm still to come from what they ate or drank); they read "Dormiste un día entero en la cama de la familia. Te levantas de paquete." ("You slept a whole day in the family's bed. You get up good as new."), and the count starts again from 0. The maximum health, the morale ceiling and its luto, keepsakes, promises and items are not changed. A player who gets up before the day is out keeps the energy they slept back and is restored in nothing else yet. A rule that speaks of the party holds for a party of one: a lone player sleeps the day in the bed alone.

#### Scenario: Solo, a day in the bed
- **GIVEN** one offline player on the storm key after the hurricane has passed, with health 40 of 100, thirst 30, hunger 20, energy 10, bleeding and sunburnt
- **WHEN** they hold interact on the family's bed for 1 s and nothing wakes them
- **THEN** they lie in it, and when 720 s of the island's clock have passed they get up with health 100, thirst, hunger and energy full, no bleeding and no sunburn, and read "Dormiste un día entero en la cama de la familia. Te levantas de paquete."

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

#### Scenario: The button still down
- **GIVEN** one offline player who holds interact on the bed until they lie down
- **WHEN** they keep holding it, and then let go
- **THEN** they stay in bed, and the next press gets them up
