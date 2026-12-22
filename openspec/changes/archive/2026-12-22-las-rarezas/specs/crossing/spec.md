## ADDED Requirements

### Requirement: The GPS holds one crossing
A run with the flag `gps_rumbo` SHALL have it spent by the first crossing whose route has a current, and on that crossing the vessel SHALL be held on course while anyone is aboard, as with a navigator. A crossing with no current SHALL leave the flag. A set sail in a squall still catches the wrong wind.

#### Scenario: Solo, one reading, one crossing
- **GIVEN** one offline player whose run has the reading, on a tarp-sail raft
- **WHEN** they cross, and later cross again under sail
- **THEN** the first crossing does not drift and the second does

### Requirement: The hand pump
While a living rider aboard carries an item with vessel-scoped `VESSEL_LEAK_RATE` or `VESSEL_SQUALL_DAMAGE` factors, open leaks SHALL drain by the first and a squall's hit SHALL be taken by the second. With several, the best one SHALL count, once.

#### Scenario: Solo with the pump
- **GIVEN** one offline player carrying the hand pump on a raft with an open leak
- **WHEN** 10 s pass and then a squall hits
- **THEN** the leak has taken half its usual, and the squall seven tenths
