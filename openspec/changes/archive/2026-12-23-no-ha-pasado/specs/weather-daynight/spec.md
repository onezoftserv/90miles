## MODIFIED Requirements

### Requirement: Weather sync
Weather state and phase SHALL be host-authoritative and synced to clients on change and on join.

The host sends the time of day, day, weather, the squall warning, the time left on the current weather and whether a squall is forecast to every client when it joins, whenever the phase or weather changes, a squall is warned or a forecast begins, and every 10 s in between. A client's clock runs between messages but never rolls weather and never builds pressure; it takes the host's values when they arrive, except that a phase or a weather that began on the client up to 3 s before the host's stays begun, and a weather that ended there up to 3 s before the host's stays ended (each change is told once), and ignores clock messages not sent by the host and values out of range. A state with no forecast value reads as no forecast. The pressure itself is never sent. With exactly 1 player (solo, offline) nothing is sent and the host's clock is the only one.

#### Scenario: Join during fog
- GIVEN the host's weather is fog and the phase is night
- WHEN a client joins
- THEN the client receives fog and night from the host

#### Scenario: Client follows a squall
- **GIVEN** a client connected to a host in calm weather
- **WHEN** the host's pressure nears its goal, breaks, and the squall starts
- **THEN** the client's forecast shows first with no horizon line, then its horizon line, then its weather is squall and the forecast is over, and the client's own pressure never left zero

#### Scenario: Joining into a forecast
- **GIVEN** a host whose squall is forecast
- **WHEN** a client joins
- **THEN** the client's forecast shows

#### Scenario: Forged clock ignored
- **GIVEN** two clients connected to a host
- **WHEN** one client sends the other a clock message
- **THEN** the other client's time and weather do not change

#### Scenario: A client a moment ahead
- **GIVEN** a client whose own count brought the hurricane in one second before the host's
- **WHEN** the host's message arrives with the hurricane still a second away
- **THEN** the hurricane goes on blowing on the client, which is told once that it came in and never that it passed

#### Scenario: A client far ahead
- **GIVEN** a client whose own count brought the hurricane in twenty seconds before the host's
- **WHEN** the host's message arrives
- **THEN** the client's sky goes back to the warning, its player does not say that the hurricane passed, and says it once when it does
