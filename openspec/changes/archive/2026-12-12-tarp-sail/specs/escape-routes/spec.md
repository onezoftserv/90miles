# Spec Delta

## ADDED Requirements

### Requirement: Tarp sail
The `tarp_sail` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/tarp_sail.tres`), needing the raft built, fitted with the vela de lona and the trade wind blowing; it is found by any player on the island while the trade wind blows. It takes everyone the raft takes, sails the raft (beached with its integrity and fittings), lasts 45–60 s before the sail's own pace, and rides the trade wind's east push of 1 tile/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one player fits, launches and steers alone.

#### Scenario: Solo sails in the trade wind
- **GIVEN** exactly one offline player beside a beached raft fitted with the sail, on an island whose next island is the coast cay, in the trade wind
- **WHEN** the player launches the raft and the crossing runs with them aboard
- **THEN** the tarp sail route starts for that player, the sail is set, and they land on the coast cay with the raft and its sail beached

#### Scenario: No sail or no wind is the raft
- **GIVEN** the same player and raft
- **WHEN** the raft has no sail, or the weather is calm
- **THEN** the launch is the raft route

### Requirement: The raft's variants
A launch from a built structure (the BUILD_SITE route named as its recipe: the raft) SHALL sail the first offered, discovered route from the same structure whose requirements hold for the sender, and the raft route otherwise. Every route started from the raft SHALL leave a fresh raft site and carry the raft's locker, as the raft's own launch does. The same holds with exactly 1 player.

#### Scenario: The launch hands over
- **GIVEN** an island offering the raft and the tarp sail, the raft fitted with the sail, the trade wind blowing and the tarp sail discovered
- **WHEN** a player launches the raft
- **THEN** the tarp sail route starts, and the raft site is empty again
