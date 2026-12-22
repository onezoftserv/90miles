## ADDED Requirements

### Requirement: The host counts the trip
In a party the count SHALL be the host's: when its run is over it SHALL send each guest the number and the twelve that go with it, the same for all but for the guest's own oficio, and whether that guest was there when the trip started. While it still has the run that ended it SHALL send it again to whoever joins or comes back, naming the run it is of. The size of the party SHALL be the most players connected at once at any moment of the trip, the dead included. Who started SHALL be known by their player id, so whoever drops and comes back is still one of them. A count from anyone but the host, malformed, out of range or for a run already counted SHALL be ignored. With the host gone before it is sent there is no count. A guest's summary SHALL not wait for it. A lone player counts their own trip and nothing is sent.

#### Scenario: One number for three screens
- **GIVEN** a host and two guests, one of whom joined on island 3 and never saw the first crossings
- **WHEN** the last of them dies at sea
- **THEN** the three games hold the same number and the same furthest mile, and the one who joined late is told they did not start the trip

#### Scenario: The bad line
- **GIVEN** a party of three that lands while the third has been dropped for more than 90 seconds and was standing
- **WHEN** the trip is counted
- **THEN** its size is 3 and nobody is counted dead

#### Scenario: Back for the summary
- **GIVEN** a guest whose line falls during the last crossing, after which the party lands
- **WHEN** they come back while the host is on the summary, within 90 seconds or after them
- **THEN** they get the same number as the others

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** the run ends
- **THEN** the count is made at once, with a party of 1
