# Spec Delta

## ADDED Requirements

### Requirement: Leash and give-up
A creature's data SHALL be able to give it a leash (`leash_tiles`), a give-up tell time (`give_up_s`) and a rest (`give_up_rest_s`); a creature without them behaves as before. A creature that chases a player SHALL give the chase up when it is farther than its leash from where that chase began, or when the player stands on ground its domains never enter: water (or swimming) for a land creature, a cell outside its water grid for a water creature. Giving up, it SHALL stop for `give_up_s` in a state named `GIVE_UP`, then go home, then rest `give_up_rest_s` before it may chase again. It SHALL not hit anyone while it gives up. All of it runs on the host. No rule here needs a second player.
- The raid crab's march is a chase once its player is within its sight radius; its home is the nest, and after its rest it goes out again while the raid lasts. A fire's light and a beached raft still hold it at their edge without a give-up.
- A land crab chases only after one of its pinches lands; its home is where the chase began; a fire's light over the player also ends the chase. Its pinch cap is unchanged.
- The reef shark gives up a living swimmer who reached the shore margin or the sand, or who drew it past its leash, then patrols again.

#### Scenario: Solo outruns a land crab's leash
- **GIVEN** one offline player pinched once by a land crab whose leash is 6 tiles
- **WHEN** the player moves 20 tiles down the beach
- **THEN** the crab chases, never gets more than about 6 tiles from where the chase began, enters `GIVE_UP` for 1 s without moving, walks back, and the player's health is still 95

#### Scenario: Solo steps into the water in front of a raider
- **GIVEN** one offline player carrying food on the beach with a released raid crab 7 tiles away, chasing
- **WHEN** the player steps into the shallows
- **THEN** the raider enters `GIVE_UP`, then goes back to its nest without entering the water, rests there, is not removed from the raid, and marches again once rested if the player is back on the sand

#### Scenario: Solo swimmer reaches the sand
- **GIVEN** one offline swimmer a reef shark circles
- **WHEN** the swimmer is on the beach
- **THEN** the shark enters `GIVE_UP`, and after its tell time it patrols; the swimmer is unharmed

#### Scenario: A creature with no leash in its file
- **GIVEN** a land crab whose data has `leash_tiles` 0
- **WHEN** it pinches one offline player who then walks away
- **THEN** it never chases and never enters `GIVE_UP`

### Requirement: Pack call
A creature's data SHALL be able to give it a pack call (`pack_call_tiles`, `pack_call_max`). When such a creature is provoked into a chase (a land crab's pinch landing; a raid crab getting its player in sight), up to `pack_call_max` living creatures of the same kind within `pack_call_tiles`, nearest first, SHALL join the chase of the same player if their own state allows it (not fleeing, carrying, resting or done with players). A creature that joined does not call again. A lone player meets the same rule: the pack is creatures, not players.

#### Scenario: Two of three answer
- **GIVEN** one offline player, a land crab next to them, three more land crabs within 5 tiles and one 12 tiles away, with a pack call of 5 tiles and at most 2
- **WHEN** the first crab's pinch lands
- **THEN** the pinching crab and the two nearest of the three chase the player; the third and the far one do not

#### Scenario: Raiders turn on the caller's player
- **GIVEN** one offline player and two released raid crabs 3 tiles apart
- **WHEN** one gets the player in sight
- **THEN** the other's quarry is that player

### Requirement: Hit windup state
Every creature SHALL carry a `windup` number from 0 (no hit coming) to 1 (the hit lands), written only by the host and synced to clients with the creature's position and state. A machine that hits SHALL raise it through the last `windup_s` seconds before each hit (the whole attack cooldown when `windup_s` is 0) and clear it when the hit lands or is called off: the raid crab's and the land crab's pinch during their attack cooldown, the reef shark through the end of a circle whose swimmer qualifies for a strike, and the crossing's shark through the last `windup_s` before its pass. Writing it SHALL not change when or whether a hit lands. A client that writes its own copy changes nothing on the host.

#### Scenario: Solo crab pinch
- **GIVEN** one offline player next to a land crab with a 1 s cooldown and a 0.6 s windup
- **WHEN** 0.3 s, 0.7 s and 1.0 s have passed
- **THEN** `windup` is 0, then about 0.5, and at 1.0 s the pinch lands for 5 and `windup` falls back

#### Scenario: Shark that will not strike
- **GIVEN** one offline swimmer who neither bleeds nor is tired, circled by a reef shark
- **WHEN** the circle ends
- **THEN** `windup` was 0 throughout

#### Scenario: Crossing pass
- **GIVEN** one offline rider and a shark pass at 20 s
- **WHEN** the crossing runs to 19.9 s
- **THEN** the warned shark's `windup` is 0 until 19 s and above 0.85 at 19.9 s, and the vessel is still whole

#### Scenario: A client sees the host's windup
- **GIVEN** a host and a client and a raid crab
- **WHEN** the host's crab has `windup` 0.6
- **THEN** the client's copy has 0.6; a value the client writes itself never reaches the host
