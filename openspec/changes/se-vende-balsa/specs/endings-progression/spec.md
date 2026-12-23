## MODIFIED Requirements

### Requirement: The raft on the last page
When a run ends with a landing, by any of the landing endings, and it is marked with what became of a raft that was held or left, the ending's credits SHALL have one line for it (`lines.md` of `y-la-balsa` and of `se-vende-balsa`), by an ending role on the run's flags, as the drowned man's is: the line of the raft that was bought back; or else the one of the raft that was seen for sale and not bought; or else the one for the door by which somebody let go of the held raft, or by which it was left with them. One at most, and of a raft left more than once only the last time is told. A run that did not land has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, the receipt crossed too
- **GIVEN** a run of one offline player marked `balsa:venta:parqueo`
- **WHEN** they land and the ending plays
- **THEN** its credits say "El recibo del parqueo también cruzó. Allá lo miraron y dijeron: qué barato."

#### Scenario: Solo, left and bought back
- **GIVEN** a run of one offline player marked `balsa:retenida:dejada` and `balsa:segunda:pago`
- **WHEN** they land and the ending plays
- **THEN** its credits say "La balsa es de segunda mano. Las dos manos son del mismo dueño.", and nothing of the clerk

#### Scenario: Solo, nobody came
- **GIVEN** a run whose number dealt nobody, and in which no raft was left
- **WHEN** its landing plays
- **THEN** no page speaks of the raft
