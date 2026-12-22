## ADDED Requirements

### Requirement: A wary thief
A night thief whose data gives it `wary_tiles` (the ship's rat: 3) SHALL keep that far off every player it is not already next to, for as long as it has somewhere to go, and SHALL leave food alone while one is that near. With nowhere to go it sits where it is. It still holds still and bites a player who walks up to it and stays. One with none (the land crab) minds nobody. The same with exactly 1 player.

#### Scenario: Solo, in its way
- **GIVEN** one offline player standing two tiles from a rat's nest, with coconuts lying by it
- **WHEN** 90 s pass
- **THEN** they are at 100 health and the coconuts are all there; and once they walk away the rat takes one

#### Scenario: Solo, crowding one
- **GIVEN** a rat in a corner and one offline player two tiles off
- **WHEN** they stand there for 5 s, and then step up to it for a second
- **THEN** nothing happens at first, and then it bites them for 3

### Requirement: Ground a thief shuns
A night thief whose data lists `shunned_terrain` (the land crab: a ship's sound and rotten plates) SHALL never step on it, SHALL go for no food that lies on it, and SHALL give up with its tell whoever it was after who stands on it. The tide moves the rest of its ground as ever. The same with exactly 1 player.

#### Scenario: Solo, the galley at night
- **GIVEN** a 1-player night, food on a ship's deck 4 tiles from a land crab and food on the sand 9 tiles from it
- **WHEN** 130 s pass
- **THEN** the crab was never on the plates, the food aboard is all there, and the food on the sand is not

#### Scenario: Solo, climbing aboard
- **GIVEN** one offline player whom a land crab has just pinched
- **WHEN** they step onto the ship's deck
- **THEN** it gives them up, and 20 s later they have lost nothing more

### Requirement: A called hunter hurries
A shark called to a place (the freighter's engine room) SHALL swim there, and to a swimmer it finds on the way, at its speed times its data's `called_speed_mult` (El Tigre: 2), until it is there or has somebody to circle. Its circle, its tell and its strike are its usual ones. One offline player is the host.

#### Scenario: Solo, the fin comes fast
- **GIVEN** one offline player over the engine and El Tigre 20 tiles away
- **WHEN** a dive counts
- **THEN** she swims five tiles a second until she circles them, and 5 s into the circle they are unhurt
