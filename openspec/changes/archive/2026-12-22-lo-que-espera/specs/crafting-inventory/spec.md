## ADDED Requirements

### Requirement: What a food or water structure waits for
A trap, a drying line, a rain catcher and a solar still with nothing to give SHALL say what they wait for when a player stands in reach: an empty trap wants bait in hand, a robbed one a fire beside it, a baited one the whole night; an empty line a raw catch in hand, a hung one the sun it has or lacks; an empty catcher the rain, or that it is filling; an empty still the sun, or that it drips. With something to press, the row goes under the verb. With nothing to press for this player and nothing else in reach, the row shows alone with no key, and a press does nothing there. Once there is something to take, the row is gone. It reads what this peer holds; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, a trap just built
- **GIVEN** one offline player beside an empty trap with nothing in hand
- **WHEN** they stand there
- **THEN** "Nasa vacía: tráele carnada en la mano." shows over it with no key; with raw fish in hand the prompt offers to bait it

#### Scenario: Solo, an empty rain catcher
- **GIVEN** one offline player beside an empty rain catcher under a clear sky
- **WHEN** they look at it, and then a squall falls
- **THEN** under its take-down verb it reads "Vacío hasta que llueva.", then "Vacío: se 'tá llenando."

#### Scenario: Solo, fish hung at dusk
- **GIVEN** a raw fish on the line at night
- **WHEN** a player looks at it
- **THEN** it reads "Sin sol del día no se seca."
