## MODIFIED Requirements

### Requirement: Thirst
Thirst SHALL drain 0.115/s (6.9/min) at rest (`la-sed`, 2026-12-14; it was 0.1/s), ×2 in direct sun (day phase, on land, not in shade), ×3 while swimming instead of the sun factor, ×0.5 at night. Work on a build that names a thirst cost adds that cost on top (a raft stage: +0.25/s, crafting-inventory "Work costs"). At 0, health drains 2/s. Coconut +15, rain cup +25, still cup +40, well cup +30. Seawater +10 then −30 over 120 s. (Base rate changed from 1/min in `docs/GAME_DESIGN.md` §4; the work cost adds to §4.) With exactly 1 player the same holds.

#### Scenario: Seawater
- **GIVEN** a player resting in shade at night with thirst 50
- **WHEN** the player drinks seawater
- **THEN** thirst reads 60 immediately and 23.1 after 120 s with no other input

#### Scenario: Working in the sun
- **GIVEN** a player on land in direct sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 66.2

#### Scenario: Swimming does not add the sun
- **GIVEN** a player swimming in the midday sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 59.3

#### Scenario: A day in the shade
- **GIVEN** a player with full thirst resting in shade at dawn
- **WHEN** one full day passes (12 real minutes)
- **THEN** thirst is about 34.5 (it was 43)

#### Scenario: Dry
- **GIVEN** a player with thirst 0 and health 100
- **WHEN** 10 s pass
- **THEN** health is 80

#### Scenario: Building the raft in the sun
- **GIVEN** a solo player in direct sun with thirst 80 holding interact on a raft site whose stage inputs are in
- **WHEN** 20 s pass
- **THEN** thirst is 70.4

### Requirement: Solo play
Every meter rule SHALL work for a single player: no meter needs a teammate to recover. A player with no living teammate is never downed, so being revived, fed or dragged by a teammate never applies to them. A lit fire keeps a lone player company at night. Drinking, eating, sleeping, fires, songs and found texts all work alone, and the drains leave one player able to survive 2 days on the sandbar on its coconuts (`la-sed`; the 3 days this said were already past the sandbar's 7 coconuts after `tuning-pass-1`, and at 0.115/s 3 days would take 11).

#### Scenario: A night alone by the fire
- **GIVEN** a solo player with morale 40 at dusk
- **WHEN** they light a fire and stay within 5 tiles of it through the night
- **THEN** morale is 45 at dawn and they never hallucinate

#### Scenario: Three solo days on the sandbar
- **GIVEN** (two days since `la-sed`; the name is kept for the archive) one player starting full at dawn with the sandbar's 7 coconuts (+15 thirst, +5 hunger each), spending half of each day phase in the sun and each night by a fire
- **WHEN** they drink a coconut whenever thirst drops below 15, for 2 in-game days
- **THEN** thirst and hunger never reach 0, 6 coconuts are used and morale never drops below 20
