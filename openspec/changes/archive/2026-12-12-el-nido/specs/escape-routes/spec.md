# Spec Delta

## ADDED Requirements

### Requirement: The turtle nest
Where a carrier with a nest (`RouteData.nest_item_id`) is placed and the island's seeded `nest_chance` roll passes, the nest SHALL lie on the free dry beach cell nearest her. Holding interact for `nest_hold_s` SHALL dig it up once and lay its eggs beside the hole; from then on the carrier SHALL carry nobody on that island, her prompt saying why. Every peer SHALL hear the dig. Solo alternative: none needed.

#### Scenario: The price is on the prompt
- **GIVEN** exactly one offline player beside Vieja's nest
- **WHEN** the prompt shows
- **THEN** it names the price: Vieja will not carry them

#### Scenario: Solo takes the eggs and loses the ride
- **GIVEN** exactly one offline player beside Vieja's nest on an island that offers her
- **WHEN** the player holds interact for 4 s on the nest
- **THEN** four turtle eggs lie beside the hole, Vieja's prompt says she will not carry them, and starting the turtle route is refused even after she is freed and fed

#### Scenario: The dig reaches a joiner
- **GIVEN** a host who dug up Vieja's nest
- **WHEN** a client joins
- **THEN** the client's nest is dug and its Vieja refuses everyone

### Requirement: Turtle eggs
Vieja's nest SHALL hold four turtle eggs, dug in 4 s by hand, on 60% of the islands that offer her. A raw egg SHALL feed a little (hunger +8) with a chance of an upset stomach and name its roasted form (hunger +15, no risk); both go in the pot as meat. Solo alternative: none needed.

#### Scenario: Solo eats the eggs
- **GIVEN** exactly one offline player holding turtle eggs and a pot on a lit fire
- **WHEN** they eat one raw, and cook two in the pot
- **THEN** the raw egg feeds a little, and the pot gives two servings of stew

### Requirement: The ghost net is there 70% of the time
The reef chain's `turtle` row SHALL set its carrier chance to 0.7 (docs/ISLANDS.md, the ghost net: 70%): when a reef's route roll picks the turtle and the net's own seeded roll fails, the turtle SHALL NOT be offered on that island and its slot goes to another route; the raft stays guaranteed. (Builds on `turtle-route`'s "Ride the turtle", not yet archived.) Solo alternative: none needed.

#### Scenario: No net, no turtle
- **GIVEN** a reef whose route roll picks the turtle and whose ghost net roll fails
- **WHEN** its routes are listed
- **THEN** the turtle is not among them, and the island still offers its rolled count with the raft
