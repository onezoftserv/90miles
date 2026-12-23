## MODIFIED Requirements

### Requirement: El cajón
The cajón fitting SHALL give the beached raft a shared locker of as many stacks as the fitting's data says (6), beside its work point. A tap SHALL open the locker panel for that player: stow the stack in hand, or take a slot's stack; the panel draws the locker's slots as the strip draws its own, the highlighted one in the ring. Keepsakes and the secret's item SHALL NOT go in. Food in it SHALL turn at its carried pace. The host SHALL hold the stacks and only move them for a player in reach.

#### Scenario: A lone player stows and takes back
- **GIVEN** exactly one player, offline, at a raft with the cajón and 3 cocos in hand
- **WHEN** they stow them from the panel and then take that slot
- **THEN** the locker holds 3 cocos, and then the player does again

#### Scenario: Food keeps turning
- **GIVEN** a raw fish in the locker and one carried, equally fresh
- **WHEN** 30 s pass
- **THEN** both have the same freshness left

#### Scenario: Out of reach
- **GIVEN** a player more than the hold reach from the locker
- **WHEN** they ask to stow
- **THEN** nothing moves
