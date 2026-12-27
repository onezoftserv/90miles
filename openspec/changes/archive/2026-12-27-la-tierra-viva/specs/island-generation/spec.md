## MODIFIED Requirements

### Requirement: Coconuts in the wind
From the moment a squall is warned until it ends, the host SHALL now and then shake one coconut loose from a palm that still holds one, has dry walkable ground beside it and stands within the tuning's distance of a living player, at most the tuning's number per squall on an island and never two at once from one palm. Every peer SHALL see a shadow on the landing cell for the tuning's warning time before it lands. For the last `fall_s` of it every peer SHALL see the coconut fall, faster and faster, from the crown it hung in, which draws one fewer from then on, to that cell. When it lands the host takes one coconut from the palm and lays one coconut pick-up there through the session's pick-up spawner; nothing is ever laid when the island is furnished, and a client lays and takes nothing. A palm stripped while the coconut fell lands nothing. In still air, with bare palms or with nobody near, nothing falls. Every number is in `coco_drops.tres`. It works the same with exactly 1 player, offline, where nothing is sent.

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

#### Scenario: It falls from its crown
- **GIVEN** one offline player near a palm drawn with two coconuts, shaken in a squall
- **WHEN** its shadow has shown for the warning time less `fall_s`, and then when it lands
- **THEN** the crown is drawn with one while the palm still holds two, the coconut is drawn going from the crown to the shadow, and once it lands the crown draws what the palm holds
