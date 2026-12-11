# Spec Delta

## ADDED Requirements

### Requirement: The cajón crosses with the raft
A launch SHALL take the locker's stacks off the raft. The host SHALL hold them at sea, where food keeps turning. On landing they SHALL be in the beached raft's locker. If no raft comes ashore (wrecked, or worn to nothing on arrival), they SHALL be lost.

#### Scenario: A lone player's cocos reach the coast cay
- **GIVEN** exactly one player, offline, launching the sandbar's raft with the cajón holding 3 cocos and a raw fish
- **WHEN** the crossing ends intact at the coast cay
- **THEN** the beached raft's locker holds the 3 cocos and the fish

#### Scenario: A wrecked raft takes the cajón down
- **GIVEN** a raft launched with a stocked cajón
- **WHEN** its crossing ends broken
- **THEN** nothing is beached and nothing of the locker remains
