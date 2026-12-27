## MODIFIED Requirements

### Requirement: A burn is said
When a player's burn starts, every peer SHALL put one of the `burnt` lines of the meter voices (by night one of `burnt_noche`, which name the cure and send nobody to a shade) over that player in the quick-chat bubble (with its cure in the bag, a line that names the cure: "A wound is said"), once per burn, as soon as the player can speak, and on their own screen not while somebody is talking to them (ui-shell "Your own head waits its turn"). The sun burns whoever it strikes in the same moment: a burn of the sun's that came with a sunstroke SHALL be said once the stroke has passed, if it is still there, and by day in the water with one of the `burnt_in_water` lines, which name the cure and send nobody to a shade. A burn that starts with less than half of a sun burn's time is a plant's (the guao, a manchineel's drip): it SHALL be said with one of the `burnt_sap` lines instead, which say that a plant burned them, never name it and never send anybody into the shade. A burn already on, also when a run is taken up again or a friend joins, says nothing more. Feedback only. Alone, the one player says it.

#### Scenario: Solo, said once
- **GIVEN** one offline player
- **WHEN** the sun burns them with a stroke, they cool off in the shade and stay burnt for a minute more
- **THEN** the stroke was said first, and then, once it had passed, one `burnt` line, once

#### Scenario: Solo, told by night
- **GIVEN** one offline player whose burn is told after nightfall
- **WHEN** the line shows
- **THEN** it is one of the three `burnt_noche` lines, and names aloe and no shade

#### Scenario: Solo, a guao at night
- **GIVEN** one offline player with no sábila
- **WHEN** they touch a guao at night
- **THEN** one `burnt_sap` line was shown over them, once, and no `burnt` line

#### Scenario: Solo, a run taken up again with an old burn
- **GIVEN** one offline player whose sun burn has less than half of its time left
- **WHEN** they continue the run
- **THEN** nothing is said of the burn, and a guao touched after it has healed still gets its own line
