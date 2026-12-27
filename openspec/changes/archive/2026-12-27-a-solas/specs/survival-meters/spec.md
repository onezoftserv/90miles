## MODIFIED Requirements

### Requirement: Thirst
Thirst SHALL drain 0.1/s (6/min) at rest, ×2 in direct sun (day phase, on land, not in shade), ×3 while swimming instead of the sun factor, ×0.9 at night (a-solas; it was ×0.5). A player with nobody else in the run, alive or dead, SHALL drain ×1.2 (`thirst_lone_factor`) at every hour, and the night SHALL take nothing off it (×1, `thirst_lone_night_factor`, in place of ×0.9); the last one left of a party drains as the party did. Work on a build that names a thirst cost adds that cost on top (a raft stage: +0.25/s, crafting-inventory "Work costs"). At 0, health drains 2/s. Coconut +15, rain cup +25, still cup +40, well cup +30. Seawater +10 then −30 over 120 s. (Base rate changed from 1/min in `docs/GAME_DESIGN.md` §4; the work cost adds to §4.)

#### Scenario: Seawater
- GIVEN a player of a party of two resting in shade at night with thirst 50
- WHEN the player drinks seawater
- THEN thirst reads 60 immediately and 19.2 after 120 s with no other input

#### Scenario: Working in the sun
- **GIVEN** a player of a party of two on land in direct sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 68

#### Scenario: Swimming does not add the sun
- **GIVEN** a player of a party of two swimming in the midday sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 62

#### Scenario: A day in the shade
- **GIVEN** a player of a party of two with full thirst resting in shade at dawn
- **WHEN** one full day passes (12 real minutes)
- **THEN** thirst is 31

#### Scenario: Dry
- **GIVEN** a player with thirst 0 and health 100
- **WHEN** 10 s pass
- **THEN** health is 80

#### Scenario: Building the raft in the sun
- **GIVEN** a solo player in direct sun with thirst 80 holding interact on a raft site whose stage inputs are in
- **WHEN** 20 s pass
- **THEN** thirst is 70.2

#### Scenario: Solo, the only one in the run
- **GIVEN** exactly one player, offline, with thirst 80
- **WHEN** 60 s pass in direct sun, or 60 s of night on land
- **THEN** thirst is 65.6 after the sun and 72.8 after the night

#### Scenario: The last one left of a party
- **GIVEN** two players, one of them dead, and a night on land
- **WHEN** 60 s pass for the living one with thirst 80
- **THEN** thirst is 74.6

### Requirement: Solo play
Every meter rule SHALL work for a single player: no meter needs a teammate to recover. A player with no living teammate is never downed, so being revived, fed or dragged by a teammate never applies to them. A lit fire keeps a lone player company at night. Drinking, eating, sleeping, fires, songs and found texts all work alone, and the drains leave one player able to reach the second nightfall on the sandbar on its coconuts (a-solas; a run sails on the first).

#### Scenario: A night alone by the fire
- **GIVEN** a solo player with morale 40 at dusk
- **WHEN** they light a fire and stay within 5 tiles of it through the night
- **THEN** morale is 45 at dawn and they never hallucinate

#### Scenario: Three solo days on the sandbar
- **GIVEN** one player starting full at dawn with 16 coconuts (+15 thirst, +5 hunger each), spending half of each day phase in the sun and each night by a fire
- **WHEN** they drink a coconut whenever thirst drops below 15, for 3 in-game days
- **THEN** thirst and hunger never reach 0, at most 16 coconuts are used and morale never drops below 20

#### Scenario: Solo, to the second nightfall on the sandbar
- **GIVEN** one player starting full at dawn with the sandbar's 7 coconuts (+15 thirst, +5 hunger each), spending half of each day phase in the sun and the night by a fire
- **WHEN** they drink a coconut whenever thirst drops below 15, until the second dusk ends
- **THEN** thirst and hunger never reach 0, 6 coconuts are used and morale never drops below 20
