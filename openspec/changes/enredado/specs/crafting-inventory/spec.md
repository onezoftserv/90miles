# Spec Delta

## ADDED Requirements

### Requirement: The net in hand
While an item that net-fishes is the item in a player's hand, interact SHALL do one of these where they stand, offered only to that player and only while they can act:
- **Throw**, when a thieving creature (a night raider or a night thief) that is not tangled is within the tuning's 4 tiles: a 0.4 s hold, pressed before anything else in reach. The host tangles the nearest such creature and every thieving creature within 2.5 tiles of it for 8 s, takes 3 uses off the net and turns what is left into the tangled net in the same slot with its uses; a net with no uses left is gone.
- **Cast**, otherwise, when they stand in shallows, brackish water or on a reef flat: a 5 s hold, pressed only when nothing else is in reach. The host takes 4 energy and one use and adds 0 to 3 raw fish by the tuning's weights, never more than the net's `catch_per_use`; fish that do not fit are lost.
While the tangled net is in hand, interact SHALL offer untangling: an 8 s hold after which the slot holds the net again with the same uses. The tangled net neither casts nor throws. Letting go early does nothing and costs nothing. While one of these is offered the ground craft point is not. None needs a bench or a teammate. Solo: one offline player casts, throws and untangles alone.

#### Scenario: Solo casts in the shallows
- **GIVEN** one offline player on a reef standing in the shallows with a net (15 uses) in hand
- **WHEN** they hold interact 5 s and the dice are the best
- **THEN** they carry 3 raw fish, the net has 14 uses and they have 4 less energy

#### Scenario: A hold cut short
- **GIVEN** the same player
- **WHEN** they hold interact 4.7 s and let go
- **THEN** nothing is caught and the net is as it was

#### Scenario: Solo nets a pack
- **GIVEN** one offline player on a beach with a net in hand, a raid crab 2 tiles away, another beside it and a third 12 tiles away
- **WHEN** they hold interact 0.4 s
- **THEN** the two near crabs are tangled for 8 s and the far one is not, and the slot holds a tangled net with 12 uses

#### Scenario: Untangling
- **GIVEN** a player with the tangled net (12 uses) in hand
- **WHEN** they hold interact 8 s
- **THEN** the slot holds a net with 12 uses
