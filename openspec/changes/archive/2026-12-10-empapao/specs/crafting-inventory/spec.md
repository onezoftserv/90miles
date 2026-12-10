# Spec Delta

## ADDED Requirements

### Requirement: Wet hands
While a player is soaked, the time they take to light a fire SHALL be the soak tuning's factor of the ordinary time, for the recipes the tuning names (the bench's fire and the fogatica), by friction or with a fast tool. No other recipe is slowed, and the fire is never refused. The prompt's ring and the host's hold read the same synced status. It works the same for one player alone.

#### Scenario: A soaked fogatica
- **GIVEN** one offline soaked player carrying a fogatica's inputs
- **WHEN** they hold interact to make it
- **THEN** the hold is 1.5 times the dry hold

#### Scenario: Other work
- **GIVEN** a soaked player
- **WHEN** they build a rain catcher
- **THEN** it takes the ordinary time
