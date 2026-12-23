## ADDED Requirements

### Requirement: What the sea sank stays sunk
A route MAY name the run flag that says its vessel is at the bottom (`RouteData.sunk_flag`; the almendrón's is `almendron_hundido`). The host SHALL set it when a crossing on that route ends broken and not caught by a cutter, and when the vessel goes no further than the journey's last island. From then on no island SHALL offer the route, no capture SHALL say that the guard sank it, and *Devuelto* SHALL leave it at the bottom; Rodríguez answers a plea he turns down as he does to a party with no car. A run that is closed and gone on with keeps the flag, also when it was closed with the vessel broken and its riders swimming still. Whoever joins or rejoins the island that vessel left SHALL know who left in it, though the island offers it no more. A crossing that ends caught leaves the flag to the capture. With exactly 1 player, offline, the same.

#### Scenario: Solo, a squall sinks the car
- **GIVEN** exactly one offline player whose almendrón breaks at sea
- **WHEN** they come ashore, and are captured two islands later with persuasion failing
- **THEN** they are sent back as without a car, and no island offers one again

#### Scenario: Solo, closed while swimming
- **GIVEN** exactly one offline player whose almendrón has just broken at sea
- **WHEN** the game closes there and the run is gone on with
- **THEN** no island offers a car

#### Scenario: Solo, the cutter rams it
- **GIVEN** exactly one offline player whose crossing in the car ends caught
- **WHEN** the capture plays and persuasion fails
- **THEN** the guard says that they sank it, as before
