## MODIFIED Requirements

### Requirement: Hidden ambush
A creature with the hidden ambush behavior SHALL wait hidden in its hole and never leave it. A player who comes within its attack range and is not creeping SHALL make it rise over its windup, drawn on every peer. Creeping is crouching or crawling on foot and, in the water, where a crouch is a dive, diving or swimming with crouch still held once the breath runs out. If that player is still in reach when the windup ends, it SHALL bite once for its damage and make them bleed. Then it SHALL go back into its hole and not rise again for its retreat time. Struck while hidden, it SHALL rise at once at whoever struck it. Solo: a lone player who creeps past, steps back during the tell, or kills it first is never bitten.

#### Scenario: Step back during the tell
- **GIVEN** a moray in its hole and a player who walks next to it
- **WHEN** the player steps two tiles away before its windup ends
- **THEN** it bites the air, takes nothing from the player, and goes back in

#### Scenario: Creep past
- **GIVEN** a moray in its hole
- **WHEN** a crouched player stands next to it
- **THEN** it stays hidden

#### Scenario: Jab it first
- **GIVEN** a hidden moray and a lone player with a spear two tiles off
- **WHEN** the player strikes
- **THEN** the sneak hit kills it and its raw fish lies in its hole

#### Scenario: Solo creeps past in the shallows
- **GIVEN** one offline player and a moray whose hole is in the shallows
- **WHEN** they pass beside it holding crouch, longer than a dive lasts
- **THEN** it stays hidden, and rises once they let go

### Requirement: The crocodile in the channels
Every mangrove key SHALL hide one or two crocodiles in its inland water: shallow or brackish cells within 1 tile of land, more than 3 tiles from deep water and at least 10 tiles from the stranded skiff. A crocodile SHALL lie sunk with only its eyes out. At night, or in fog, it SHALL rise, over a 1 s tell, at a player within 2 tiles, and if they are still in reach take 40 health and grab them ("Grab and rescue"). It SHALL NOT rise by day without fog, at a crouched or crawling player, one who crouches in the water included ("Hidden ambush"), at one in a lit fire's light, or at one who is down, captive or already held. Raw or roasted crab or fish lying within 2 tiles SHALL draw it first: it eats one piece and stays down 30 s. After any lunge it SHALL swim back to its spot and stay down 30 s. With exactly 1 player, offline, the same rules hold.

#### Scenario: Solo, fog by day
- **GIVEN** one offline player walking within 2 tiles of a crocodile by day
- **WHEN** the fog is in
- **THEN** it rises at them as at night

#### Scenario: Solo steps back from the tell
- **GIVEN** one offline player on the bank within 2 tiles of a crocodile at night
- **WHEN** its head comes up and they walk out of reach within the second
- **THEN** it bites the air, they lose nothing, and it stays down 30 s

#### Scenario: Solo passes by day, crouched or by firelight
- **GIVEN** one offline player beside a crocodile
- **WHEN** it is day, or they crouch, or they stand in a lit fire's light
- **THEN** it does not rise

#### Scenario: Solo throws it a crab
- **GIVEN** one offline player beside a crocodile at night with raw crab on the ground in its reach
- **WHEN** it rises
- **THEN** it eats one crab, the player loses nothing, and they have 30 s to pass

#### Scenario: Two crocodiles, one player
- **GIVEN** a player within reach of two crocodiles
- **WHEN** both rise at them
- **THEN** one grabs them and the other bites the air

## ADDED Requirements

### Requirement: What a tip says works
The tip, note or place description about a creature or a piece of ground SHALL name only what works against it in the game, in both languages: a way past it, what it eats, where it waits and what tells its strike. A tip SHALL NOT give a creature's own behaviour (leaving, coming closer, making a sound) that it does not have. Solo and offline the texts are the same.

#### Scenario: Solo shuffles past a stingray
- **GIVEN** one offline player who has read the stingray's note
- **WHEN** they shuffle over it crouched, and later walk back over it upright
- **THEN** it does not sting the first time, has not moved, and stings the second, as the tip says

#### Scenario: Solo swims over urchins
- **GIVEN** one offline player in the shallows, barefoot
- **WHEN** they swim over the urchins
- **THEN** they are pricked, and neither the tip nor the note says swimming is a way across
