## MODIFIED Requirements

### Requirement: Companions drawn aboard
A companion that boarded a crossing SHALL be drawn on that crossing on every peer, a late joiner included, from the companion record the host sends (where it is and its route's riders). Nothing new is sent. It is drawn in its own composed look:
- sitting on an intact shared deck (raft, car, boat, turtle, the mended launch), each in a seat of its own, clear of the riders' spots;
- in the water beside the riders, cut at the water line, on a swimmers' route, a board route or once the deck has broken, when it swims there from its seat, and there it goes on stroking to keep up, each out of step with the next.

Nothing is drawn for it once the crossing has ended. It works the same for one offline player.

#### Scenario: Solo, Papo on the launch
- **GIVEN** one offline player and Papo beside the mended launch
- **WHEN** the player sails it
- **THEN** Papo is drawn seated on the launch's deck for the whole crossing

#### Scenario: A client sees him aboard
- **GIVEN** a host and a client, both riders of a crossing that Papo boarded
- **WHEN** each peer draws the crossing
- **THEN** both draw Papo seated in the same seat on the deck

#### Scenario: The deck breaks
- **GIVEN** a companion seated on a raft's deck
- **WHEN** the raft breaks at sea
- **THEN** the companion goes into the water from its seat and is drawn swimming to its place beside where the deck was

### Requirement: What a companion brings
A companion whose block names things it brings SHALL, on the host, toss one of them (as many as its block says, one unless it does) to the nearest living player standing on dry ground within 4 tiles, 45 s after it stands on an island with its badge asking for nothing, or for nothing but a refill of a dry flask, and another each 180 s after that (Marisol 300 s), six an island at the most. The time SHALL not run while it asks for anything else (thirst, hunger, a cure, its health). Every peer SHALL see the thing fly from the companion's hand to the ground 12 px before the player's feet, on the companion's side (at their feet where that ground is water), where it is a pick-up like any other. The run's claims SHALL remember each one by the island's number and its turn, so an island begun again or a run gone on with gives none of them a second time. The things SHALL come in the block's order, beginning at the island's number. With exactly one player offline it works the same.

#### Scenario: Solo, one as an island begins and another on a long stay
- **GIVEN** one offline player with Yusnavy beside them, his flask full
- **WHEN** 45 s pass, and then 180 s more with him looked after
- **THEN** one coconut flies to the ground before the player's feet, then another, and never more than six on that island

#### Scenario: Solo, first things first
- **GIVEN** one offline player with a thirsty Yusnavy, his flask dry
- **WHEN** 50 s pass
- **THEN** he brings nothing, and once he has been given a drink he does
