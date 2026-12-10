# Spec Delta

## ADDED Requirements

### Requirement: Coconuts in the wind
From the moment a squall is warned until it ends, the host SHALL now and then shake one coconut loose from a palm that still holds one, has dry walkable ground beside it and stands within the tuning's distance of a living player, at most the tuning's number per squall on an island and never two at once from one palm. Every peer SHALL see a shadow on the landing cell for the tuning's warning time before it lands. When it lands the host takes one coconut from the palm and lays one coconut pick-up there through the session's pick-up spawner; nothing is ever laid when the island is furnished, and a client lays and takes nothing. A palm stripped while the coconut fell lands nothing. In still air, with bare palms or with nobody near, nothing falls. Every number is in `coco_drops.tres`. It works the same with exactly 1 player, offline, where nothing is sent.

#### Scenario: A shadow, then a coconut
- **GIVEN** one offline player near a palm that holds coconuts, in a squall's gusts
- **WHEN** the palm is shaken
- **THEN** a shadow shows on a dry cell beside it, the palm still holds its coconuts, and after the warning time the palm holds one less and a coconut pick-up lies on that cell

#### Scenario: Still air
- **GIVEN** one offline player near a palm in calm weather
- **WHEN** two minutes pass
- **THEN** nothing falls

#### Scenario: The squall's share
- **GIVEN** a palm full of coconuts and a player beside it
- **WHEN** the gusts last ten minutes
- **THEN** no more than the tuning's number have fallen, and the next squall counts again

#### Scenario: A client only watches
- **GIVEN** a host and one client on an island with one palm
- **WHEN** the host shakes it
- **THEN** the client sees the shadow where the host said, lays no pick-up and takes no coconut from its own palm, and gets the pick-up from the host's spawner

### Requirement: The knock
From the tuning's island number on (the third, counting the run's first as 1), a player standing within the tuning's radius of the landing cell when the coconut lands SHALL lose the tuning's Salud, never below the tuning's floor, so a coconut never downs or kills. Before that island nobody is knocked. A player who steps out from under the shadow loses nothing. Solo: the same.

#### Scenario: No knock on the first islands
- **GIVEN** one offline player on island 1 standing on the landing cell
- **WHEN** the coconut lands
- **THEN** their Salud is unchanged

#### Scenario: A small knock later
- **GIVEN** one offline player on island 3 at Salud 50 standing on the landing cell
- **WHEN** the coconut lands
- **THEN** their Salud is 44 and they are on their feet

#### Scenario: The floor
- **GIVEN** the same player at Salud 10
- **WHEN** a coconut lands on them
- **THEN** their Salud is still 10
