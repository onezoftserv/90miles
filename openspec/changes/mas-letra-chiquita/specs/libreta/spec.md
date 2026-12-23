## MODIFIED Requirements

### Requirement: The heading in the libreta
On landing, the libreta of each living player who rode a crossing with a small print ("The small print of a heading" of `journey`) SHALL gain one extra line, the one of that print (`lines.md`), after the island's own, shown on the card and kept as every line about somebody met; each print once a run. The two that speak of the island are written when it happens and not on landing: `avioneta` as the plane that was sold has gone, seen or not, and `visita` as every soldier of the guard that was sold is far enough from the dinghy for it to be taken ("The patrol dinghy" of `island-generation`), with the fire already lit, for each living player who is on the island then, however they came. The print SHALL go with the crossing's result, so a run of one player put down on the island and gone on with still writes it; a player who was not aboard gets none, nor does the guest of a party's run gone on with. A crossing that ended in a capture writes none. El amarillo has his own pool of three for "The NPC in the libreta". With exactly 1 player, offline, the same.

#### Scenario: Solo, over the shoals
- **GIVEN** one offline player who leaves island 3 on the raft by a heading with `bajo`
- **WHEN** they land on island 4
- **THEN** the card shows, after the island's own, "Vine por el bajo. Ni un tiburón. A lo último hasta los extrañaba."

#### Scenario: Solo, swimming the same way
- **GIVEN** one offline player who leaves island 3 for the same island with the pod
- **WHEN** they land
- **THEN** no line speaks of the shoals

#### Scenario: Solo, caught on the way
- **GIVEN** one offline player caught by the cutter on a crossing by a heading with `lancha`
- **WHEN** they begin the island before again
- **THEN** no line speaks of the clean sea

#### Scenario: Solo, the plane that was announced
- **GIVEN** one offline player who swam to the island of a heading with `avioneta`
- **WHEN** the plane has gone
- **THEN** the libreta has "El papel decía que pasaba una avioneta, y pasó. Toda la vida leyendo titulares, y la que cumple es la letra chiquita."

#### Scenario: Solo, the fire put out in time
- **GIVEN** one offline player on an island reached by `visita` who puts the fire out before the guard sees it
- **WHEN** they leave the island
- **THEN** no line speaks of the guard

#### Scenario: Somebody who joined later
- **GIVEN** a client who joined on island 4
- **WHEN** the lines of the crossing before it are written
- **THEN** that client's libreta has none of them
