## MODIFIED Requirements

### Requirement: Route finds
An island that offers a route with `island_finds` SHALL lay those items as host pick-ups, one stack per item, on land a player can walk to from the landing, at least 10 steps from it and 8 apart, never scaled by party size. Where no such cell is left (the last buoy's deck), a find SHALL lie on a free dry cell a player walks to from the landing, clear of the ground the raft is worked on, 2 tiles from the other finds while they fit and never on top of anything else that lies there. The binoculars swim SHALL lay one pair of binoculars. Solo alternative: none needed.

#### Scenario: The wreck's parts are on the island
- **GIVEN** an island offering the wreck
- **WHEN** its pick-ups are laid
- **THEN** 4 nails, 2 resin and a fuel drum lie on walkable land

#### Scenario: Binoculars on the sandbar
- **GIVEN** exactly one offline player on the sandbar, which offers the binoculars swim
- **WHEN** its pick-ups are laid
- **THEN** one pair of binoculars lies on walkable land at least 10 steps from the landing

#### Scenario: Solo, the instruments on the buoy's deck
- **GIVEN** exactly one offline player landed on the last buoy, which offers the Gulf Stream
- **WHEN** its pick-ups are laid
- **THEN** a compass and the charts lie apart on the deck, off the raft's ground
