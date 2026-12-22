## ADDED Requirements

### Requirement: Two companions talk
Every pair of companions SHALL have one exchange: a state `con_<other>` in the talk of one of the two, with a line of its own and the other's answer, in Spanish and English, each fitting a call window. Ashore, when no companion has news to tell ("Word gets round"), the host SHALL let two companions who stand within 8 tiles of each other, one of them within 7 tiles of a player who has not heard their exchange in an earlier run, have it: the opening line over the opener's head and, once it can be read (15 characters a second, at least 2.5 s), the answer over the other's. Among pairs who can, the companion who has spoken least this run opens. It shares the gap between two words of "Word gets round" (100 s).

An exchange SHALL be told at most once a run, and what was told SHALL come back with a saved run. No exchange SHALL start while the hurricane blows, nor on an island where a player or a companion was lost, until the next landing; a companion who is frightened, hiding, in the water or gone SHALL neither open nor answer. The lines a player hears count as heard ("Nobody starts over"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two companions together
- **GIVEN** a lone player ashore with Papo and El Chino beside them, no news to tell and no runs behind them
- **WHEN** ten seconds go by
- **THEN** El Chino asks Papo to fix his phone, over his own head, and a few seconds later Papo answers over his

#### Scenario: Solo, once
- **GIVEN** that exchange already told this run, or in an earlier run this player's profile still remembers
- **WHEN** the same two stand together near the player
- **THEN** they do not repeat it

#### Scenario: News comes first
- **GIVEN** a lone player with two companions just after a capture
- **WHEN** ten seconds go by
- **THEN** one of them speaks of the capture, and the exchange waits its turn

#### Scenario: Not over a loss
- **GIVEN** a party that has just lost a companion on this island
- **WHEN** the two who are left stand together
- **THEN** they have no exchange before the next island
