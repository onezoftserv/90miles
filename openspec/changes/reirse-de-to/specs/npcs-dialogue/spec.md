## ADDED Requirements

### Requirement: Reírse de to'
What the people of the cays, the companions, the libreta, the rites and the endings say SHALL be fun to read more often than it is sad: people laugh at their own troubles, at the system, and with the quirks of whoever they miss. A line that tells of a death, a loss or a missing person SHALL keep its fact and SHALL end on a laugh or on going on, not on silence. No line SHALL laugh at a death itself, or be cruel to a teammate, and no line SHALL give a count of the dead. Quiet warmth is allowed, and so is the dry Spanish of officials. The same words serve one player and four: with exactly 1 player, offline, the lone player reads no other tone.

#### Scenario: Solo, a line that speaks of a death
- **GIVEN** every line a lone player can hear in every talk, rite and ending
- **WHEN** they are searched for the words of death and weeping
- **THEN** each line found is listed with the laugh or the way on it carries, and a new one that is not listed fails the check

#### Scenario: Solo, beside a wrecked raft
- **GIVEN** one offline player beside the empty life vest of a wrecked raft
- **WHEN** they hold the rite there
- **THEN** the line their libreta gains tells the goodbye and has a laugh in it

#### Scenario: Marisol's husband
- **GIVEN** one offline player who meets Marisol under the palm
- **WHEN** she tells of the raft that flipped
- **THEN** she says she has not seen her husband since and that he must be looking for parking, and nobody in the game says he drowned

## MODIFIED Requirements

### Requirement: Yunior's errands in the endings
Yunior's ending roles SHALL read his errands from the run's flags. *El Niño* (arrived): with the charger, his phone finds signal and a message from his mother; told, his uncle's watch is on his wrist; lied to and never told, he leaves word with the shore for a man in a blue cap, that he went ahead. *Devuelto*, alive with the charger: his mother's call reaches the cutter's deck. *Los que llegamos*, lost: the empty chair's phone has the charger plugged in, in place of the plain line. Solo: the same with one player.

#### Scenario: El Niño, both errands
- **GIVEN** a 1-player run ending in El Niño with `yunior_el_telefono_done` and `yunior_tio_done` set
- **WHEN** the ending's pages are built
- **THEN** the beach holds his phone line and then his watch line, and not his blue-cap line

#### Scenario: El Niño, the lie
- **GIVEN** El Niño with only `yunior_tio_callado_done` set
- **WHEN** the pages are built
- **THEN** the beach holds his blue-cap line and neither his phone nor his watch line

#### Scenario: Devuelto with the phone
- **GIVEN** a run ending Devuelto with `companion_yunior_alive` and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the deck holds his call line; without the charger, or with Yunior dead, it does not

#### Scenario: The empty chair, charged
- **GIVEN** Los que llegamos with Yunior lost and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the empty chair holds the charged-phone line and not the plain one; without the flag it holds the plain one
