## ADDED Requirements

### Requirement: Set pieces aboard a ship
A ship's deck plan MAY name set pieces and the spot each stands at. On an island made from a chain with such a plan, every peer SHALL have each of them as the island's set-piece cell at that spot of the ship as she lies, worked out from the place of the ship's POI, with no line of its own in the island's text; whether it stands follows the rules of "Set pieces on a drawn island". The spot SHALL lie in one of the plan's rooms, and no pick-up is laid on it. One player offline: the same.

#### Scenario: The same cell from the text
- **GIVEN** a shipwreck reef made for run seed 3 and the layout a client reads from its text
- **WHEN** their set-piece cells are compared
- **THEN** they are the same, in the captain's cabin, and the text names no set piece

#### Scenario: A plan that is wrong
- **GIVEN** a plan whose set piece names a spot in a wall, or no spot
- **WHEN** the plan is checked
- **THEN** the check names that set piece

### Requirement: The captain's chest
Every shipwreck reef SHALL hold the captain's chest (`cofre_del_capitan`) in the captain's cabin, on a sound plate a player reaches on foot. It has three drawers and offers three choices, none of which needs a key, a tool or a teammate: the binoculars, the cast net, or the solar charger. The one who opens a drawer gets that one thing in their bag, or at their feet when it has no room, and the other two lock for the rest of the run. The binoculars no longer lie in the cabin. One player offline can take any of the three.

#### Scenario: Solo takes the net
- **GIVEN** one offline player at the chest
- **WHEN** they pick the cast net
- **THEN** a cast net is in their bag, the chest is closed with its second drawer out, and asking for the binoculars gives nothing

#### Scenario: Two hands
- **GIVEN** a host and a client at the chest
- **WHEN** the client asks for the charger and the host, right after, for the binoculars
- **THEN** only the client gets a thing, and both see the third drawer out

#### Scenario: A joiner
- **GIVEN** a chest with a drawer taken
- **WHEN** a third player joins on that island
- **THEN** they see the same drawer out and cannot open it
