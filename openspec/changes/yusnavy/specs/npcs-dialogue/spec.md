# Spec Delta

## ADDED Requirements

### Requirement: Yusnavy on the rocks of a reef cay
Yusnavy SHALL stand on the reef cay of islands 4 to 5 that the companion lot picks for him (chance 0.35), on the nearest rock cell a player can walk to from the landing, at most once a run. The first talk SHALL play his greeting and joining lines and he SHALL join the party. His lines, spawn rule, skill, status and ending roles SHALL be data (`resources/npcs/yusnavy.tres`, `dialogue/yusnavy_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the reef cay the lot picked for him
- **WHEN** they talk to the man on the rocks
- **THEN** they hear his greeting and his offer of stones and the rope, and he walks after them

### Requirement: Yusnavy's arm
A companion with a stone range SHALL, decided by the host each step, throw a stone at the nearest creature within that range that can be struck and is on to someone, at most once per its stone period, for its stone damage times its THROWN_DAMAGE factor (Yusnavy: 6 tiles, every 2.5 s, 1 x 3). A companion with ROPE_THROW SHALL haul the nearest living player in the water within its ability range (Yusnavy: 10 tiles) who is out of breath or chased by a creature onto the free dry cell nearest it, at most once per its rope cooldown (10 s). Each throw SHALL show one of its lines over it on every peer. Neither SHALL act while an active status turns its skills off, nor once it is dead.

#### Scenario: A crab goes for the lone player
- **GIVEN** one offline player with Yusnavy and a crab that goes for them within 6 tiles of him
- **WHEN** the host steps
- **THEN** the crab takes 3, and a second stone 2.5 s later kills it

#### Scenario: Out of breath in the water
- **GIVEN** one offline player out of breath in the water 6 tiles from Yusnavy
- **WHEN** the host steps
- **THEN** the player stands on dry ground beside him

#### Scenario: The client is hauled by the host
- **GIVEN** a host and a client, and the client's player out of breath in the water near Yusnavy
- **WHEN** the host steps
- **THEN** the host hauls it ashore and the client's own body follows

### Requirement: A night's rest for a companion
A crossing whose riders swim for more than a companion's swim line (Yusnavy: 20 tiles; the swim's length is the route's shortest duration times the crossing's scroll and the route's speed) SHALL give it its injury status on landing (Yusnavy: `brazo`, which turns his skills off). A status cured by a night's rest SHALL leave a companion at the first dawn after it was ashore with the party from nightfall; landing during the night SHALL NOT count. While such a status is active the companion's badge SHALL say it needs a night ("Necesita una noche") and a talk SHALL play its `rest_needed` lines.

#### Scenario: A swim and a night ashore
- **GIVEN** one offline player who swims a crossing with Yusnavy
- **WHEN** they land
- **THEN** his arm is sore, he throws nothing and his badge says "Necesita una noche", until the dawn after a night ashore

### Requirement: At most three companions a run
At most 3 companions SHALL stand in a run, Papo's wreck counted: a companion that has not stood yet this run SHALL stand only while fewer than 3 have.

#### Scenario: The wreck after three
- **GIVEN** a run in which three companions have already stood
- **WHEN** an island with the wreck loads
- **THEN** Papo does not stand
