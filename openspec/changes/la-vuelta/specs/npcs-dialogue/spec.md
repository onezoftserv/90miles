## MODIFIED Requirements

### Requirement: Yunior follows his first feeder
A companion whose follow mode is FIRST_FEEDER SHALL walk after the player who fed it first while that player is alive and on the island, and after the nearest player otherwise. A feeder who has launched is off the island from the launch, not from the landing. When its feeder is dead or off the island, the next player to feed it SHALL become its feeder. Solo: the lone player is his feeder.

#### Scenario: Two players
- **GIVEN** a host and a client, and the client's player fed Yunior first
- **WHEN** the host's player stands nearer him than the client's
- **THEN** he walks after the client's player

#### Scenario: The feeder sails first
- **GIVEN** Yunior ashore, the player who fed him at sea on a crossing and a teammate still on the island
- **WHEN** the teammate walks away from him
- **THEN** he walks after the teammate

## ADDED Requirements

### Requirement: The smugglers' deal and price are plain to every player
The next talk with a crew that has made its offer hands over the price, so the prompt over them SHALL read the pay words ("Pagar el viaje") on the screen of the player who heard it, host or client, while that player carries something they would take. A player who has not heard the offer keeps the ordinary talk words. A deal companion (El Chino) guarantees the deal only while alive and with the party: one dead, left behind or lost at sea does not.

#### Scenario: A client hears the offer
- **GIVEN** a host and a client carrying 2 rope, and a crew that deals tonight
- **WHEN** the client talks to them once
- **THEN** nothing is taken, and the client's prompt reads "Pagar el viaje" while the host's own player's does not

#### Scenario: Solo, El Chino lost at sea
- **GIVEN** one offline player with no deal background whose El Chino was lost at sea
- **WHEN** a crew sees them
- **THEN** the island's own roll decides between the deal and the robbery
