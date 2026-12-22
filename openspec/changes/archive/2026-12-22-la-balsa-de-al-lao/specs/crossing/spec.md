## ADDED Requirements

### Requirement: The other balseros' raft
On a raft crossing left from the second island or later, the other balseros' raft SHALL pass 15% of the time, on dice of its own that move no other beat, 6 or 7 tiles from the deck's middle. A line SHALL announce it. While it is in sight a rider aboard SHALL be able to hail it once from the rail on its side: every rider gains 8 Ánimo and the raft rows on. Not hailing it SHALL cost nothing. Clients SHALL mirror the host's outcome, and one offline rider plays it exactly as a party does.

#### Scenario: A lone rider hails strangers
- **GIVEN** one offline player on a crossing whose plan holds the other raft
- **WHEN** they hail it from the rail
- **THEN** they gain 8 Ánimo and the raft is still on the sea

#### Scenario: Nobody hails it
- **GIVEN** one offline player on that crossing
- **WHEN** the raft goes past
- **THEN** a line says so and no Ánimo is lost

### Requirement: What was done ashore answers at sea
In a run that did the other balseros' favour, the hail SHALL give every rider 15 Ánimo and the rider who hailed one gift (an inner tube, a can or a coconut). In a run that robbed them, whether or not it helped them before, nobody SHALL be able to hail them, and as they row away every rider SHALL lose 5 Ánimo.

#### Scenario: A lone rider meets the ones they helped
- **GIVEN** one offline player whose run gave them the rope
- **WHEN** they hail the raft
- **THEN** they gain 15 Ánimo and one gift

#### Scenario: A lone rider meets the ones they robbed
- **GIVEN** one offline player whose run robbed them
- **WHEN** the raft comes into sight
- **THEN** no hail is offered, and they lose 5 Ánimo as it rows away
