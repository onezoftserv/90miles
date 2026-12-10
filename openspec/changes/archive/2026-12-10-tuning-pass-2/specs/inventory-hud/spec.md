# Spec Delta

## ADDED Requirements

### Requirement: The launch prompt names a whole raft
A raft's launch prompt SHALL add the line "Entera: las amarras aguantan." ("Whole: the lashings will hold.") while the raft's integrity is at least 0.9 of its maximum, so the player learns what a full mend buys (crossing "Lashings that hold"). It never shows with the warning or the refusal line. Solo the same.

#### Scenario: Solo at the raft
- **GIVEN** one offline player at a beached raft of maximum 100
- **WHEN** its integrity is 100, then 90, then 89, then 40
- **THEN** the line shows at 100 and at 90 and not at 89 or 40
