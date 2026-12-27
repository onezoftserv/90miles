## ADDED Requirements

### Requirement: Company aboard
On a crossing, a player who rides a vessel with at least one living companion of the party SHALL have the company aura of "Ánimo auras", with its own rate and keeping company at night, once however many companions and teammates are aboard. A companion on another vessel or ashore, or who is no company on land either (Papo with a dry flask), SHALL give nothing. With exactly 1 player, offline, the same.

#### Scenario: Solo, two companions on the raft
- **GIVEN** exactly one player, offline, on a raft at night with two companions aboard and no stove lit
- **WHEN** the meters are worked out
- **THEN** the company aura counts once and the lonely night takes nothing

#### Scenario: Solo, nobody aboard
- **GIVEN** exactly one player, offline, on a raft with no companion
- **WHEN** the meters are worked out
- **THEN** there is no company aura

#### Scenario: Solo, Papo with a dry flask
- **GIVEN** exactly one player, offline, on a raft with Papo alone, whose flask was dry as they left
- **WHEN** the meters are worked out
- **THEN** there is no company aura, and nothing sinks for him either

## MODIFIED Requirements

### Requirement: Ánimo auras
Morale SHALL also change by the Ánimo auras a player stands in. An aura is a row of data (`animo_auras.tres`) with an id, a rate in morale per second (above 0 lifts, below 0 sinks), a radius in tiles and whether it keeps a player company at night. A creature, a structure's recipe and a set piece each name at most one aura by id. Each tick the host adds, for each player, the rates of the auras within their radius of that player; auras of the same id count once however many are in range, and different ids add. A living teammate in play carries the company aura (+2 a minute within 5 tiles, keeps company) and a lit fire carries the fire aura (+4 a minute, within 5 tiles, keeps company), so the company and fire rules of "Morale" are these two rows. The night drain SHALL apply only while no aura in range keeps company. A structure that can be lit carries its aura only while lit. The rule is the same with exactly 1 player, who has the company aura only from a companion (ashore within its radius, or "Company aboard") and can also hold the night off with a fire or a place that keeps company.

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
