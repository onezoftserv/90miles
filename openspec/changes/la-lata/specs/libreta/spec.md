## ADDED Requirements

### Requirement: The tin in the libreta
The host's libreta SHALL gain one extra line (`lines.md`), kept as every line about somebody met and each once a run: on landing on the island after the one where the host left something of their own in the tin, after that island's own; and there and then when a tin from another trip is opened, one if it was as they left it and another if somebody had swapped it. A guest's libreta has none of them, and nothing is written for what a guest left. With exactly 1 player, offline, that player is the host.

#### Scenario: Solo, a present
- **GIVEN** one offline player who left a rope in the tin on island 3
- **WHEN** they land on island 4
- **THEN** the card shows, after the island's own, "En una lata dejé algo pa'l próximo viaje. Hacía tiempo que nadie me regalaba na'."

#### Scenario: Solo, thought better of it
- **GIVEN** the same player, who took the rope back out before leaving
- **WHEN** they land on island 4
- **THEN** no line speaks of the tin

#### Scenario: Somebody else's present
- **GIVEN** a host and a guest, and a compass the guest left in the tin
- **WHEN** they land on the next island
- **THEN** neither libreta has a line about it
