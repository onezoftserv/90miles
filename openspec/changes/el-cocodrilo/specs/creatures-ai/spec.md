## ADDED Requirements

### Requirement: The crocodile in the channels
Every mangrove key SHALL hide one or two crocodiles in its inland water: shallow or brackish cells within 1 tile of land, more than 3 tiles from deep water and at least 10 tiles from the stranded skiff. A crocodile SHALL lie sunk with only its eyes out. At night, or in fog, it SHALL rise, over a 1 s tell, at a player within 2 tiles, and if they are still in reach take 40 health and grab them ("Grab and rescue"). It SHALL NOT rise by day without fog, at a crouched or crawling player, at one in a lit fire's light, or at one who is down, captive or already held. Raw or roasted crab or fish lying within 2 tiles SHALL draw it first: it eats one piece and stays down 30 s. After any lunge it SHALL swim back to its spot and stay down 30 s. With exactly 1 player, offline, the same rules hold.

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

### Requirement: A creature that is gone holds nobody
When a creature that holds a player is killed, tangled in a net, put to sleep or removed from the island, the player SHALL be free at once and able to move.

#### Scenario: Solo kills the boa that holds them
- **GIVEN** one offline player held by a boa or a crocodile
- **WHEN** a blow kills it
- **THEN** the player can walk

## MODIFIED Requirements

### Requirement: Grab and rescue
The crocodile grab SHALL drag 1 tile/s down its water toward deep water, for at most 6 s; three weapon hits within 5 s by teammates release the player. In any party size the grabbed player may mash interact: each second first rolls a 50% escape, and only a failed roll costs that second's 10 health; a second without a mash rolls nothing and costs nothing. In place of a cost that would leave the player at 15 health or below, the crocodile SHALL let go. The grab, its damage and the mash are the same for every party size. The old crocodile has no grab ("The old crocodile guards its nest"). (Changes docs/BESTIARY.md "Sea crocodile".)

#### Scenario: Teammates break the grab
- GIVEN a crocodile dragging a player 1 tile/s toward deep water
- WHEN teammates land three weapon hits on it within 5 s
- THEN the player is released

#### Scenario: Solo mash, roll before damage
- GIVEN a 1-player run whose player, at 60 health after the lunge, is grabbed by a crocodile 3 tiles from deep water
- WHEN the player mashes, the first roll fails and the second succeeds
- THEN the player is released after 2 s at 50 health, 1 tile from deep water

#### Scenario: Solo player and the old crocodile
- GIVEN a 1-player run whose player at 100 health is lunged at by the old crocodile for 80 damage
- WHEN the lunge lands
- THEN the player is at 20 health and bleeding, held by nobody, the same as in co-op

### Requirement: Crocodile death roll
When a crocodile's drag reaches deep water, or its 6 s are up, before the grab ends, the crocodile SHALL death-roll: the player takes 20 damage and starts bleeding, and the grab ends there. In place of a roll that would leave the player at 15 health or below, it SHALL let go.

#### Scenario: Solo player dragged into deep water
- GIVEN a 1-player run whose player, at 60 health after the lunge, is grabbed 2 tiles from deep water and does not mash
- WHEN the drag reaches deep water after 2 s
- THEN the player takes 20 damage (40 health), starts bleeding and is released in deep water

#### Scenario: Solo in a closed pond
- GIVEN a 1-player run whose player is grabbed in a pond that joins no deep water and does not mash
- WHEN 6 s have passed
- THEN the roll comes there and the player is released, still in the pond

#### Scenario: Solo and weak
- GIVEN a 1-player run whose player is at 30 health after the lunge
- WHEN the drag runs its course
- THEN the crocodile lets go without the roll
