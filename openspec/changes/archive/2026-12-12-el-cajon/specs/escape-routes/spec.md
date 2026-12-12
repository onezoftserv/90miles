# Spec Delta

## ADDED Requirements

### Requirement: El cajón
The cajón fitting SHALL give the beached raft a shared locker of as many stacks as the fitting's data says (6), beside its work point. A tap SHALL open the locker panel for that player: stow the stack in hand, or take a slot's stack. Keepsakes and the secret's item SHALL NOT go in. Food in it SHALL turn at its carried pace. The host SHALL hold the stacks and only move them for a player in reach.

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

### Requirement: The cajón on every peer
Clients SHALL send stow and take as intents to the host. Every peer SHALL see the locker and its stacks as the host has them, a joiner included.

#### Scenario: A client stows through the host
- **GIVEN** a host and a client at a raft with the cajón, the client carrying 2 cocos
- **WHEN** the client stows them from its panel
- **THEN** the host's locker holds them, the client's copy shows them, and the client's player carries none

### Requirement: El fogón de lata
The fogón fitting SHALL give the beached raft a tin stove. A hold with one fuel and one tinder SHALL light it for the tuning's time. While it burns the pot SHALL cook on it as on a fire. Lighting SHALL raise smoke, but it SHALL NOT count as a lit fire. A launch SHALL take the stove and the pot on it to sea (fogon-a-bordo, crossing "The fogón goes to sea"). Every peer SHALL see it lit and the pot on it.

#### Scenario: A lone player cooks on the raft
- **GIVEN** exactly one player, offline, at a raft with the fogón, carrying a stick, dry grass, a pot and 2 raw fish
- **WHEN** they light it, set the pot, put the fish in and cook
- **THEN** the dish is theirs, and when it burns out the pot offers its contents back
