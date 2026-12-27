## MODIFIED Requirements

### Requirement: Nobody hides from a cutter that sees nothing
While fog blinds the cutter, its warning and the call of its side SHALL say that it cannot see, and SHALL NOT say to tie down, to lie flat or to put a light out. Both cutters, the guard's and the American one, SHALL have such lines in both languages, each within two rows. Its call then asks nothing, so it SHALL be drawn as news, with no red edge and no signal of danger, unless it chases them already. With the air clear the lines are the usual ones, and when it clears while the cutter is there its side SHALL be called again, as a danger. Solo, offline, the same.

#### Scenario: Solo, the cutter in the fog
- **GIVEN** one offline rider on a raft in fog with a cutter due from the east
- **WHEN** it is called
- **THEN** the row says that it is on the right and cannot see them, with no red edge

#### Scenario: Solo, the fog lifts over it
- **GIVEN** the same rider, told so
- **WHEN** the fog lifts before the cutter has gone by
- **THEN** the row calls it again and says to tie down or paddle the other way
