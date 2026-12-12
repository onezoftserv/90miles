# Spec Delta

## ADDED Requirements

### Requirement: The last reef's tour
Island 6's far arms SHALL lay 6 hicaco and 12 dry grass (each as many as fit, at least one) at least 80% of the walk from the first landing cell to the island's farthest land, 12 and 11 tiles apart, as "monte" pieces: a hicaco there takes a 1 s hold and a dry grass a 1.5 s hold (`crafting_tuning.tres`), as island 5's far arms do. Over run seeds 1 to 10 the median collect-everything tour of island 6, walking plus holds, SHALL be 220 to 280 s. Islands 1 to 4 are unchanged. With exactly 1 player the same holds: the tour is a lone arrival's.

#### Scenario: A lone player tours the last reef
- **GIVEN** island 6 of run seeds 1 to 10, each with exactly 1 player, offline
- **WHEN** the collect-everything tour is measured from the first landing cell, with every harvest hold
- **THEN** the median is between 220 and 280 s

#### Scenario: Pulling grass on the far arm
- **GIVEN** a lone player beside a dry grass on island 6's far arm
- **WHEN** they hold interact
- **THEN** it comes up after 1.5 s, and a press alone does not take it
