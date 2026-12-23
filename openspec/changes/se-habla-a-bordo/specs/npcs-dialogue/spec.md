## ADDED Requirements

### Requirement: The companions talk at sea
On a crossing with companions aboard an intact shared vessel, the host SHALL let one of them at a time say one line of the state `mar` of its talk, chosen by what the crossing is doing. Each line names its moment: `salida` (the first 14 s, from the third second), `tiburon`, `golpe` and `turbonada` (from 1.5 s to 12 s after a shark passed, after a rock or debris hit the vessel or a swell landed, and after a squall blew), `tierra` (the last fifth of the crossing) or `yuma` in its place on the final crossing, and `calma` (17 s with no line and no leak open, at most twice). What just happened goes first, then land, then setting off, then the calm. When a rider falls in while the vessel floats, one line of `borda` comes 1 s later, and when the vessel breaks one of `agua`; each comes at most once a crossing and waits for no quiet moment, and while the vessel stays broken nobody says anything else.

Every companion SHALL have at least three lines for `salida` and `tierra`, four for `calma`, two for `tiburon`, `golpe`, `borda` and `agua`, and one for `turbonada` and `yuma`, in Spanish and English, each in at most 2 rows of a call window. There are at least 11 s between two lines, at most 5 lines in a crossing and at most 3 from the same companion, `borda` and `agua` aside; the one who has said least goes first. A line SHALL be said at most once a run, which a saved run keeps, and of the lines left the one the crossing's first rider has not heard in an earlier run, or heard longest ago, comes first.

Nobody SHALL speak, `borda` and `agua` aside, while the crossing's HUD calls a danger or a cutter bears down, or while a rider is in the water. Nobody SHALL speak at all on a swimmers' or a board route, after a rider died on that crossing, or on the way out of an island where the party lost somebody. Only the riders of that crossing see a line, and it counts as heard for them ("Nobody starts over"). It chooses words only: no hazard, meter or route changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, setting off
- **GIVEN** a lone player who sails the raft with Papo aboard
- **WHEN** three seconds of a quiet crossing go by
- **THEN** Papo says a line about setting off, in a window by him, and later one or two about the calm

#### Scenario: Solo, a shark goes by
- **GIVEN** a lone player at sea with Papo while the HUD calls a fin
- **WHEN** the shark passes
- **THEN** Papo says nothing until it has gone by, and then speaks of the shark

#### Scenario: Solo, not the same words
- **GIVEN** a lone player whose profile remembers one of Papo's lines about setting off
- **WHEN** they set off with Papo in a new run
- **THEN** he says another one, and none of his lines comes twice in that run

#### Scenario: The raft breaks
- **GIVEN** a lone player and a companion on a raft that breaks
- **WHEN** a second goes by in the water
- **THEN** the companion says one line about it, and then swims

#### Scenario: Solo, overboard
- **GIVEN** a lone player whom a swell throws off the raft, with Papo aboard
- **WHEN** a second goes by
- **THEN** Papo shouts at them once to climb back on, whatever else the crossing is calling

#### Scenario: Two riders
- **GIVEN** a host and a client who sail together with a companion, and a third player who stayed on the island
- **WHEN** the companion speaks
- **THEN** both riders read the same words by the companion, and the player on the island reads nothing
