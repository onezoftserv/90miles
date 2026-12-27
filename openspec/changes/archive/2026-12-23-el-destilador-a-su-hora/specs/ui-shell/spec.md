## MODIFIED Requirements

### Requirement: Spoken water know-how
A player SHALL say, in the meter lines' bubble, how to make water when they hold what it takes: thirsty (under 50) with a nailon and a plastic jug, no still standing on the island and sun for one (ashore and out of the water, by day, with no rain, fog or norte's grey sky: what a still counts, its shade aside); thirsty within 3 tiles of a lit fire (the raft's stove aside) with a plastic jug and the pot (in the bag or standing on that fire); and ashore and out of the water, in the squall's warning, with a packed catcher (a tarp alone makes no catcher off the bench). A tip whose time has not come waits: it is not counted as said. Each is said once per island (the rain line once per warning), and only when the player is free to speak, like the meter lines; a peer that does not know a teammate's bag does not say it for them.

#### Scenario: Solo, thirsty with the still's parts
- **GIVEN** a solo run, offline, with exactly 1 player on a reef carrying a nailon and a plastic jug, and no still on the island
- **WHEN** their thirst falls under 50
- **THEN** a still line shows over them once, and falling under 50 again on the same island says nothing more

#### Scenario: A still already up says nothing
- **GIVEN** the same player with a still standing on the island
- **WHEN** their thirst falls under 50
- **THEN** no still line shows

#### Scenario: The squall's warning with a kit
- **GIVEN** a solo player carrying a packed rain catcher
- **WHEN** the squall's warning starts
- **THEN** a rain line shows over them once

#### Scenario: Solo, thirsty at night
- **GIVEN** a solo run, offline, with exactly 1 player on a reef at night, thirsty, carrying a nailon and a plastic jug
- **WHEN** the night passes and the sun comes up on them still thirsty
- **THEN** no still line shows at night, and one shows in the morning

#### Scenario: Solo, not in the rain, in the water or at sea
- **GIVEN** the same player by day in a squall, in fog, under the norte's grey sky, swimming, or aboard the raft
- **WHEN** their thirst is under 50
- **THEN** no still line shows; in the water or aboard the raft a squall's warning with a packed catcher shows no rain line either
