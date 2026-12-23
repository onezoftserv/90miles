## MODIFIED Requirements

### Requirement: Morale
Morale SHALL drain −30 on an ally's death and −10 per squall (both hit every player), −5/min at night with no teammate and no lit fire within 5 tiles, and restore +2/min with a teammate within 5 tiles, +4/min within 5 tiles of a lit fire, +5 per fire lit, +15 per song (Músico), +10 per found text read. A player is hallucinating while they are in the lowest Ánimo tier (entered below 20 and left only at 25 or more; see "Ánimo tiers") or while visions are forced (see "Forced visions"). What they then see is drawn for them alone and is never a fake resource. (Threshold changed from 0 in `docs/GAME_DESIGN.md` §4; the 20 to 25 band added by `animo-tiers`.)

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
- **THEN** morale is 54

#### Scenario: Sitting by the fire brings the color back
- **GIVEN** a lone hallucinating player with morale 15 at night
- **WHEN** they light a fire and stay within 5 tiles of it for 76 s
- **THEN** morale is over 25 and they are no longer hallucinating

### Requirement: Ánimo auras
Morale SHALL also change by the Ánimo auras a player stands in. An aura is a row of data (`animo_auras.tres`) with an id, a rate in morale per second (above 0 lifts, below 0 sinks), a radius in tiles and whether it keeps a player company at night. A creature, a structure's recipe and a set piece each name at most one aura by id. Each tick the host adds, for each player, the rates of the auras within their radius of that player; auras of the same id count once however many are in range, and different ids add. A living teammate in play carries the company aura (+2 a minute within 5 tiles, keeps company) and a lit fire carries the fire aura (+4 a minute, within 5 tiles, keeps company), so the company and fire rules of "Morale" are these two rows. The night drain SHALL apply only while no aura in range keeps company. A structure that can be lit carries its aura only while lit. The rule is the same with exactly 1 player, who has no company aura and can hold the night off with a fire or a place that keeps company.

#### Scenario: A place lifts morale within its radius
- **GIVEN** one offline player with morale 50 by day, 3 tiles from the Virgencita (+0.1 a second within 4 tiles)
- **WHEN** 60 s pass
- **THEN** morale is 56; 5 tiles from her, 60 more seconds change nothing

#### Scenario: A wreck sinks it, and two count once
- **GIVEN** one offline player with morale 50 by day, 1 tile from two wrecked rafts (-0.1 a second within 4 tiles each)
- **WHEN** 60 s pass
- **THEN** morale is 44

#### Scenario: Company is one aura
- **GIVEN** a player with two living teammates within 5 tiles
- **WHEN** the host works out the morale rate
- **THEN** it is +2 a minute, once; a dead teammate and a rider waiting out of play give nothing

#### Scenario: Something that keeps company stops a lone night
- **GIVEN** one offline player with morale 50 at night, 1 tile from a cross (keeps company) and no fire
- **WHEN** 60 s pass
- **THEN** morale has not fallen; with the cross gone, 60 more seconds take 5

#### Scenario: A fire's embers give nothing
- **GIVEN** a built fire that has gone out
- **WHEN** a player stands beside it at night with no teammate
- **THEN** the night drain applies; lit again, it does not

#### Scenario: A creature's aura follows it
- **GIVEN** a shore soldier (aura `miedo`, 5 tiles) 2 tiles from a player
- **WHEN** the host works out the morale rate
- **THEN** it includes -0.1 a second; with the soldier 6 tiles away it does not
