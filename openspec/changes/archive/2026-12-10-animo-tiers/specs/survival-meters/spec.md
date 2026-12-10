# Spec Delta

## MODIFIED Requirements

### Requirement: Morale
Morale SHALL drain −30 on an ally's death and −10 per squall (both hit every player), −5/min at night with no teammate and no lit fire within 5 tiles, and restore +2/min with a teammate within 5 tiles, +5 per fire lit, +15 per song (Músico), +10 per found text read. A player is hallucinating while they are in the lowest Ánimo tier (entered below 20 and left only at 25 or more; see "Ánimo tiers") or while visions are forced (see "Forced visions"). What they then see is drawn for them alone and is never a fake resource. (Threshold changed from 0 in `docs/GAME_DESIGN.md` §4; the 20 to 25 band added by `animo-tiers`.)

#### Scenario: Ally dies
- GIVEN a player with morale 45
- WHEN an ally dies
- THEN morale is 15 and the player is hallucinating

#### Scenario: Alone at night
- **GIVEN** a player with morale 50 and no teammate within 5 tiles at night
- **WHEN** 60 s pass
- **THEN** morale is 45

#### Scenario: Company
- **GIVEN** a player with morale 50 and a teammate 4 tiles away
- **WHEN** 60 s pass
- **THEN** morale is 52

#### Scenario: A fire ends the hallucinations
- **GIVEN** a hallucinating player with morale 15
- **WHEN** they light a fire, and then a second one
- **THEN** after the first morale is 20 and they are still hallucinating; after the second morale is 25 and they are not

#### Scenario: A fire keeps a lone player company
- **GIVEN** a player with morale 50, no teammate within 5 tiles and a lit fire 3 tiles away at night
- **WHEN** 60 s pass
- **THEN** morale is 50

## ADDED Requirements

### Requirement: Ánimo tiers
Morale SHALL put each player in one of three tiers read from data (`animo_tuning.tres`), each entered when morale falls below its `enter_below` and left upward only when morale is at its `leave_at` or more: *Entero* at rest, *Bajón* (below 50, left at 55) and *Hundío* (below 20, left at 25). Between a tier's two values the player stays in the tier they were in, so a morale that wobbles on a line changes the tier once. The tier is derived on every peer from the morale that peer has and is not itself sent. The lowest tier's entry value SHALL equal `hallucinate_below`. A lone player moves through the tiers by the same rules.

#### Scenario: Entering and leaving Bajón
- **GIVEN** one offline player at rest
- **WHEN** morale goes to 50, then 49.9, then 54.9, then 55
- **THEN** the tier is Entero, Bajón, Bajón, Entero

#### Scenario: A wobble changes the tier once
- **GIVEN** a player at rest
- **WHEN** morale alternates between 49 and 51 twenty times
- **THEN** the tier changed once and is Bajón

#### Scenario: A client's copy
- **GIVEN** a client whose copy of a player receives morale 10 from the host
- **WHEN** the value is set
- **THEN** that copy's tier is Hundío without any tick on the client

### Requirement: The lowest tier wears you out
While a player is in a tier whose data names an energy drain (Hundío: 0.1 per second), the host SHALL take that much energy per second, never taking energy below the tier's floor (25) and never changing energy that is already under it. No other tier costs energy, and forced visions cost none. The rule needs no teammate: a lone player pays it and ends it alone by raising morale to 25 (two fires lit, a found text read after a fire, a song).

#### Scenario: Solo drain
- **GIVEN** one offline player with morale 10 and energy 100, at rest
- **WHEN** 10 s pass
- **THEN** energy is 99

#### Scenario: The floor
- **GIVEN** the same player with energy 25.5
- **WHEN** 30 s pass
- **THEN** energy is 25; with energy 12 instead it stays 12

#### Scenario: Bajón is free
- **GIVEN** a player with morale 40
- **WHEN** 60 s pass
- **THEN** energy has not changed and they are not hallucinating

### Requirement: Forced visions
The host SHALL be able to make a player hallucinate at any morale for a time, by setting the `HALLUCINATING` status for that long (`forced_vision_s`, 60 s, unless the cause names its own). Three things do: the beach mushroom when its 40 % chance comes up (120 s, its effect's own time); the second swig of rum within 120 s of the first (60 s); and the moment sunstroke starts (60 s, once per sunstroke). A longer time already running is not cut short. Curing the status ends them. They do not change the Ánimo tier and carry no energy cost. A dead player gets none. A lone player gets them by the same rules.

#### Scenario: Solo eats the mushroom
- **GIVEN** one offline player with morale 100 and hunger 50
- **WHEN** they eat a beach mushroom and the roll is 0.1
- **THEN** they are hallucinating for 120 s and then are not; with a roll of 0.9 they never were

#### Scenario: Solo drinks twice
- **GIVEN** one offline player with a bottle of rum
- **WHEN** they take a swig, and 10 s later another
- **THEN** they are not hallucinating after the first and are for 60 s after the second; two swigs 121 s apart bring none

#### Scenario: Sunstroke
- **GIVEN** a player whose heat reaches 100
- **WHEN** sunstroke starts
- **THEN** they are hallucinating for 60 s, and the sunstroke lasting longer does not start them again

#### Scenario: A cure
- **GIVEN** a player 5 s into forced visions
- **WHEN** the status is cured
- **THEN** they are no longer hallucinating
