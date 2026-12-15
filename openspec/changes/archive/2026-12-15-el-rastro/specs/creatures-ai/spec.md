# Spec Delta

## ADDED Requirements

### Requirement: A shore soldier reads a lost player's tracks
A shore soldier whose chase by sight broke SHALL search the place it lost the player as before. When that search ends with nobody found, and the player it lost is still a target, stands on land and is within `track_tiles` (10) of the searched place, hidden or not, the soldier SHALL take the cell the player stands on as its new lost position and search it, spending one of `track_reads` (1) reads. A player in the water SHALL NOT be tracked. With no reads left, or when the player is out of reach, it SHALL give up the tracks. The numbers are in `patrol_boat.tres`; 0 turns tracking off. With exactly 1 player the same holds.

#### Scenario: Solo, hides a few tiles on
- **GIVEN** a run with exactly 1 player, offline, chased by a soldier 3 tiles behind on the sandbar
- **WHEN** the player crouches in scrub, then runs on to other scrub 4 to 9 tiles from there and crouches again before the soldier has searched the first place
- **THEN** the soldier searches the first place for 3 s and finds nobody, walks to where the player hides, searches there and captures them

#### Scenario: Moves on far
- **GIVEN** a lone player who hid from a chasing soldier
- **WHEN** they are hidden on land 11 tiles from where it lost them as its search there ends
- **THEN** they are not found, not tracked, and left alone

#### Scenario: Water keeps no tracks
- **GIVEN** a lone player who hid from a chasing soldier
- **WHEN** they are in deep water 4.5 tiles from where it lost them as its search there ends
- **THEN** they are not found and not tracked

#### Scenario: One read
- **GIVEN** a soldier that read a lost player's tracks once
- **WHEN** the player moves 4 tiles on again before its second search ends
- **THEN** that search finds nobody and the soldier reads no more tracks
