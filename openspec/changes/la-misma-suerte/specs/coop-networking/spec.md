## ADDED Requirements

### Requirement: Players in seat order before a die
Where the host puts the players in order and then rolls which of them, or rolls for each in turn, the order SHALL be that of their seats (0 to 3, the host's first), and between two who hold one seat for a while, who joined first. The number a connection has SHALL decide nothing. These are the lightning, the plane, the drone, a scattered landing and the bird that picks a rider when several carry as much food. With exactly 1 player there is nobody to order and nothing changes.

#### Scenario: Two parties, one number
- **GIVEN** two parties of three on the storm key with one run number, whose connections have other numbers, standing in the same places at the same moment
- **WHEN** the lightning falls for the third time
- **THEN** it falls on whoever stands at the same place in that order in both

#### Scenario: Solo
- **GIVEN** one offline player on the storm key
- **WHEN** the lightning falls
- **THEN** it falls where it did before this change for the same run number and the same place

### Requirement: The first island waits for the trip
With a lobby open, the first island's creatures SHALL not be placed nor move until the trip starts, so that everybody finds the sandbar as its number laid it, however long the lobby took. A player who joins a trip under way finds it as it is. Its patrol boats SHALL be counted as for one player, as they were when the island was laid out in the lobby. Alone there is no lobby and the creatures begin with the run, as before.

#### Scenario: A slow lobby
- **GIVEN** a host who waits 3 minutes for a friend, on a run number whose sandbar has food on the sand within 8 tiles of a gull's palm (18 does on 2026-12-23)
- **WHEN** the trip starts
- **THEN** all of that food is there

#### Scenario: One boat for a party too
- **GIVEN** a lobby of 4 players
- **WHEN** the trip starts
- **THEN** the sandbar has the one patrol boat it has for one player, as before, and none is beside the beach in the first second

#### Scenario: Solo
- **GIVEN** one offline player who picks "Jugar a solas"
- **WHEN** the run starts
- **THEN** the sandbar's creatures are placed on the first frame, as before
