## ADDED Requirements

### Requirement: The hotel's pictures
The hotel SHALL be drawn in own work, in the game's outline, light and palette (`docs/ART_RULES.md`), sized against its people and with nothing on it that is a real hotel's, chain's or place's: the paved ground and its edges; the pool with its rim and its lit water; the main building, a front of 16 tiles with its porch, that opens round whoever stands behind it; a bungalow; the ranchón; the shed; the thatched umbrella; the lounge chair with its towel; six pedal boats with their numbers and the hook with the raft's 7; the clothesline with sheets; the guard's booth, the arch, the stage with its string of bulbs and its microphone, and the loudspeaker; and the looks of the hotel's things: the beach umbrella folded round its pole, told at a glance from the thatched ones, which are open and give shade; the air mattress, the curtain cord, the detergent jug and the jug's empty place. The stop is the one there is already. The people: Evelio with his keys and his lantern, from the front, the back and the side; Zenaida folding a sheet; Cuco sitting and walking; the singer, the trio and four guests who dance. The lantern lights a circle as wide as he sees by night, seen as a light on the ground and told from the moon's. Everything is told from what stands beside it at 640×360, by day, at dusk and at night, and an empty place where something was taken looks empty. Nothing of it changes the simulation. With exactly 1 player the same.

#### Scenario: Solo, what can be taken
- **GIVEN** one offline player at the row of lounge chairs, by day and at night
- **WHEN** the screen is captured with every pole in its place, and again with two of them taken
- **THEN** in both it can be told at a glance which umbrellas are left

#### Scenario: Solo, which one is mine
- **GIVEN** one offline player at the landing
- **WHEN** the screen is captured at the pedal boats
- **THEN** the raft is told from the other six, with its number and its hook, and once it is free it has neither
