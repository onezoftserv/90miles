## ADDED Requirements

### Requirement: Two neighbours who come back
Two more neighbours SHALL have a file of their own, each as likely as any other, under every rule of "Neighbours at sea", "A stretch kept for the neighbour" and "Answering a neighbour", with the words of this change's `lines.md` at the rail, in the libreta and in the ending.

- `bote`: two people in a rowboat; side with her (`si`) or with him (`no`); either, 4 Ánimo for every rider. Both speak: he in a bubble over his own head, 2 s after hers (data).
- `correo`: a bottle with a form, for which a rider speaks; check yes (`si`) or no (`no`); either, 4 Ánimo for every rider.

Either answer SHALL also set the run flag its file names (`vecino:vuelve:bote`, `vecino:vuelve:correo`). A goodbye without an answer SHALL not. With exactly 1 player the same.

#### Scenario: Solo takes a side
- **GIVEN** one offline player on a raft with the rowboat alongside
- **WHEN** they hold the second point for 1 s
- **THEN** he says "¡Por fin! Once años esperando un testigo.", their Ánimo rises by 4 and the run has the flags `vecino:bote:no` and `vecino:vuelve:bote`

#### Scenario: Solo stays out of it
- **GIVEN** the same meeting and a player who only paddles
- **WHEN** the rowboat drifts off
- **THEN** the run is marked `vecino:bote:pasa`, has no `vecino:vuelve:bote`, and nobody waits on the next island

#### Scenario: The other eight keep their runs
- **GIVEN** 2,000 run numbers read with the eight neighbours of `vecinos-de-mar` alone and again with these two
- **WHEN** the two readings are compared
- **THEN** every number that had nobody still has nobody, and every number whose neighbour changed now has one of these two
