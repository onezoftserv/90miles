## ADDED Requirements

### Requirement: The final approach at island 6
The shipped journey's island 6 SHALL be the final approach, `final_sandbar`, on every run: its stop offers only `final_sandbar`, it is the journey's last island and its mile is 70; island 5's mile is 52, so the last leg (20 miles) stays the journey's longest. Leaving it is the run's final crossing. Islands 3 to 5 keep their pools. With exactly 1 player, offline, the lone player's run ends on it the same way.

#### Scenario: Every run's sixth island is the final bar
- **GIVEN** the shipped journey
- **WHEN** island 6's offers are dealt for run seeds 0 to 300
- **THEN** each deal offers `final_sandbar` alone, `Journey.is_last(6)` is true, `Journey.mile_at(6)` is 70 and `Journey.mile_at(5)` is 52

#### Scenario: Solo reaches the final bar
- **GIVEN** a 1-player run, offline, on island 5
- **WHEN** the raft leaves island 5 and the crossing ends
- **THEN** the party lands on island 6, `final_sandbar_6`, and leaving it is the final crossing
