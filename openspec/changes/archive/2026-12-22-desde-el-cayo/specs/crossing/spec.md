## MODIFIED Requirements

### Requirement: Encounters at sea
On a raft crossing left from the coast cay (the journey's island 2) or later, each encounter in the crossing tuning (a castaway on a wrecked raft, a turtle tangled in a net, a dolphin pod, another raft) SHALL rarely drift down a lane by its own chance. Each SHALL name in its data the first island of the journey it may be met leaving; the ramp's stage, which is 0 on both opening islands, SHALL only add to its chance. A rider who takes it SHALL help it: every rider's Ánimo SHALL rise and that rider SHALL receive its gift (a thing from the castaway's wreck, the turtle's tangled net). An encounter that drifts past the vessel untaken SHALL lower every rider's Ánimo. The crossing SHALL show a line for either outcome, and clients SHALL mirror the host's outcome.

#### Scenario: A lone rider pulls the castaway aboard
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway
- **WHEN** they take the castaway from the deck
- **THEN** their Ánimo rises, they carry one more item, and the line says the castaway is aboard

#### Scenario: A lone rider leaves the castaway behind
- **GIVEN** the same crossing
- **WHEN** the castaway drifts past the vessel untaken
- **THEN** the rider's Ánimo falls and the line says the castaway fell behind

#### Scenario: A lone rider frees a tangled turtle
- **GIVEN** one offline player on a raft crossing whose plan holds a turtle in a net
- **WHEN** they take her from the deck
- **THEN** their Ánimo rises and they carry the tangled net

#### Scenario: A lone rider reaches out to a passing pod
- **GIVEN** one offline player on a raft crossing whose plan holds a dolphin pod
- **WHEN** they take it from the deck
- **THEN** their Ánimo rises and they carry nothing more

#### Scenario: Never off the sandbar
- **GIVEN** a crossing left from the sandbar
- **WHEN** its plan is rolled
- **THEN** it holds no castaway

#### Scenario: Solo, the second crossing can meet somebody
- **GIVEN** one offline player leaving the coast cay by raft, in a run whose seed deals that crossing a castaway
- **WHEN** they launch
- **THEN** the castaway drifts by, as on any later crossing, and nobody drifted by on the crossing before it
