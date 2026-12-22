## ADDED Requirements

### Requirement: A press is not lost with its intent
When a client's interact button goes down in intents the host never applies, the host SHALL make that press with the next intent of that client it applies. A press still under way SHALL end first. Several such presses SHALL count as one, and a button held all through SHALL not count as a new press.

#### Scenario: A tap while the host stood still
- **GIVEN** a client's player beside a rope, and a host that stands still for 2 s
- **WHEN** the client taps interact in the part of those seconds the rate limits refuse
- **THEN** the player takes the rope once the host goes on

#### Scenario: Let go and pressed again
- **GIVEN** a client holding the button when the host stops
- **WHEN** it lets go and presses again meanwhile, beside a rope
- **THEN** the host sees a new press and the player takes the rope

#### Scenario: Held all through
- **GIVEN** a client holding the button from before the host stopped until after
- **WHEN** a rope lands at its feet meanwhile
- **THEN** the rope stays on the ground

#### Scenario: One offline player
- **GIVEN** one offline player beside two ropes
- **WHEN** they tap interact once
- **THEN** they take one
