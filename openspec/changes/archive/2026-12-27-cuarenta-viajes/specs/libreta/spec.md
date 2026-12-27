## MODIFIED Requirements

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, fond and with a laugh in it, as at a Cuban wake, never at the death itself, never a name or a count); else, on a cay none of whose lines this player has read in this run or an earlier one, a line about that cay; else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the line of "A line per island". The `worn` and the `night` line SHALL be written only while the one in turn was read no later than the line "A line per island" would write, a line never read counting as the oldest, so that neither pool comes round sooner than the rest. The `worn` and `night` pools SHALL hold at least 8 lines each.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the cay's, the stop's, the worn one or the night one

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

#### Scenario: Solo, the first time on a cay with a worn raft
- GIVEN a 1-player offline run whose player has never written about the blue hole
- WHEN they arrive there at night on a raft under 50 integrity
- THEN the line is about the blue hole, and the next run that gets there the same way writes a worn raft's line

#### Scenario: Solo, the night lines all read
- GIVEN a 1-player offline run whose player has read every line of the `night` pool and of the cay, and not every one of the stop's
- WHEN they arrive there at night on a sound raft
- THEN the line is one of the stop's they have not read, and the night one waits for a run in which it was read longer ago
