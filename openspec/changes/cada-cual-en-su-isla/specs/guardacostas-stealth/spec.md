## ADDED Requirements

### Requirement: A captive is not chased

A patrol boat SHALL end its chase of a swimmer once they are captive, whoever captured them, and SHALL NOT start one on a captive. With one player offline a haul ends the only chase there is.

#### Scenario: Another boat hauls the swimmer first
- **GIVEN** two boats chasing one swimmer, with teammates free ashore
- **WHEN** the first boat hauls the swimmer aboard
- **THEN** the second ends its chase and does not haul them

#### Scenario: A captive in deep water
- **WHEN** a captive aboard one boat is within another boat's water spot
- **THEN** that boat starts no chase
