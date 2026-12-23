## MODIFIED Requirements

### Requirement: Run flags on every peer
Each run flag the host sets or clears SHALL reach every client in the run, and a client that joins the run, or rejoins and takes back its player, SHALL get the host's whole set, before the world state that builds its island or crossing, so the ending and every flag-gated line read the same flags on every peer. A client never sets or clears a run flag itself; a message not from the host, or naming an empty or overlong flag, changes nothing. Exactly 1 player, offline, is their own host: their flags work as before and nothing is sent.

#### Scenario: A solo player's flags
- **GIVEN** one offline player who crosses in the almendrón
- **WHEN** the crossing starts
- **THEN** `almendron_a_bordo` is set in their run and no flag message was sent

#### Scenario: A client sees a flag the host set
- **GIVEN** a host and a client in the run
- **WHEN** the host sets `galleguito_a_bordo`, and later clears a flag it had set
- **THEN** the client's run has `galleguito_a_bordo` set, and the cleared flag is cleared there too

#### Scenario: A joiner gets the flags so far
- **GIVEN** a host whose run has set `rode_with_ramon` and `almendron_a_bordo`
- **WHEN** a client joins the run
- **THEN** the client's run has both flags set

#### Scenario: The same ending on both
- **GIVEN** a host and a client who land together with `almendron_a_bordo` set on the host
- **WHEN** each shows its summary
- **THEN** both cards show the almendrón line

#### Scenario: The island and the crossing are built with them
- **GIVEN** a host whose run has `almendron_hundido` set on an island that rolled the almendrón, or `caridad_lamp` set on the final crossing
- **WHEN** a client joins, or drops and rejoins
- **THEN** the client's island offers no car and draws none, or its crossing draws the beam and rides the host's current
