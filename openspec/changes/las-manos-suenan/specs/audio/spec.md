## ADDED Requirements

### Requirement: Holds are heard
- A timed hold whose prompt has a row in `game/resources/hand_sounds.tres` SHALL be heard on every peer near it from where the worked thing stands: its start sound as it starts, its tick each time the row's seconds pass while it lasts, and its end sound only when the hold reached its time. A teammate's SHALL be read from the row the host already sends of their work, and be softer than this player's own.
- A row's prompt that this peer's own player finishes with one press SHALL be heard once at the press.
- Repairs SHALL have work rows of their own (`work_fx_tuning.tres`): `work_hammer` for nailing and for machines, `work_saw` for oars, `work_rag` for seams, `work_sand` for pits, graves and caves.
- A step done on a carrier whose care is a repair SHALL sound `care_done`; feeding a carrier SHALL still sound `munch`.

#### Scenario: Solo, digging where the cross is
- **GIVEN** one offline player digging a buried cache
- **WHEN** they let go half way, and then dig it to the end
- **THEN** `find_box` is heard once, at the end of the second try

### Requirement: A player's own hands are heard
This peer's own player SHALL hear, once each: the use of an item by its action (eating, drinking, bandaging, taking apart, mixing, opening); a tool as it wears out, and never one set down or handed over; a thing set down; a press for a thing the bag has no room for; a fish as it comes to the bag from a hold that fishes; a try that brought up nothing; and what they wore as the wind takes it.

#### Scenario: Solo, the last blow
- **GIVEN** one offline player with a tool on its last use
- **WHEN** that use is spent
- **THEN** `tool_break` is heard once

### Requirement: Bodies and heavy things are heard
Every peer near SHALL hear, from its place: a player going under and coming up; a player lying down to rest; a thing handed from one player to another; a heavy find lifted, scraping each stretch it is dragged, and dropped; a branch cut in the mangrove, a flare thrown and a net falling on an animal. What a peer sees for the first time SHALL make no sound.

#### Scenario: Solo, under a drone
- **GIVEN** one offline player swimming
- **WHEN** they dive for half a second and come up
- **THEN** `dive_under` and then `come_up` are heard, once each

### Requirement: The dominoes lock is heard
On the peer that has the lock's dials open, each turn of a dial and each wrong try SHALL be heard; and on every peer near, the box as it opens.

#### Scenario: Solo, the right code
- **GIVEN** one offline player at the box with its dials open
- **WHEN** they try a wrong code and then the right one
- **THEN** `lock_wrong` is heard, and then `lock_give`

### Requirement: The hands' sounds never change the simulation
The sounds of this change SHALL write nothing to the session, its bodies or its things, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Reading only, alone
- **GIVEN** one offline player standing still
- **WHEN** they are listened for five seconds
- **THEN** nothing is heard and nothing about them changed
