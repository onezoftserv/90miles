## ADDED Requirements

### Requirement: The deck's edge
A rider aboard who walks to the edge of their deck (or board) SHALL stop there, on the planks. Only one who goes on walking outward for the tuning's `edge_push_s` (0.8 s, data) without a break steps off into the water. What throws a rider in (a squall, a swell, a shark, the raft breaking, a body put past the edge) does so at once. The host counts the push; a client keeps its own rider on the planks until the host says they fell. With exactly 1 player, offline, the same.

#### Scenario: Solo reaches for the paddle
- **GIVEN** one offline rider at the centre of a raft
- **WHEN** they walk west until they reach the edge and half a second more
- **THEN** they stand on the planks by the paddle, aboard, and no energy was spent

#### Scenario: Solo goes on pushing
- **GIVEN** the same rider at the edge
- **WHEN** they hold west for a second and a half
- **THEN** they are in the water

#### Scenario: Four short pushes are not one
- **GIVEN** the same rider at the edge
- **WHEN** they push west for half a second four times, letting go in between
- **THEN** they are aboard

## MODIFIED Requirements

### Requirement: Falling in
A rider who falls in (thrown by a squall, by the raft breaking or by going on walking off the edge of the deck, "The deck's edge") SHALL lose 10 energy and swim alongside the vessel. Every second in the water costs 3 energy times the route's swim drain factor, moving or not. A swimmer at 0 energy floats and loses 10 health a second until pulled or climbed aboard, or dead. Solo rules (last stand) apply to a lone swimmer.

#### Scenario: Thrown in costs energy
- GIVEN a raft rider at energy 80 who is not tied down
- WHEN a squall throws them in and they stay in the water 5 s
- THEN their energy is 80 - 10 - 15 = 55

#### Scenario: A swimmers' route pays no fall-in cost
- GIVEN a swimmers' route
- WHEN its riders start the crossing in the water
- THEN nobody pays the 10 energy, only the per-second drain

#### Scenario: Solo swimmer finishes a swim crossing
- GIVEN a 1-player run whose player starts binoculars-and-swim at energy 100 on its 60 s crossing with swim drain factor 0.4
- WHEN the crossing runs to its end
- THEN the player is alive with energy 28 and the crossing ends at 60 s

