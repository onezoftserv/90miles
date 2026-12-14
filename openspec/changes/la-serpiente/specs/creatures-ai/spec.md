## ADDED Requirements

### Requirement: The sea snake
The far reefs (islands 4 and 5 of a run, on reef islands) SHALL hide one or two sea snakes in their coral. A sea snake SHALL behave like the moray (hidden until a player walks upright into reach, a tell, one bite, back into its hole), but its bite SHALL poison (25 health over 60 s) instead of bleeding. Noni SHALL clear the venom; aloe SHALL not.

#### Scenario: A lone player is bitten and cures it
- **GIVEN** one offline player wading past a sea snake's coral upright
- **WHEN** it rises and bites
- **THEN** they lose a little health and are poisoned, not bleeding; eating aloe leaves the poison, eating noni clears it

#### Scenario: The moray is unchanged
- **GIVEN** one offline player beside a moray's hole
- **WHEN** it bites
- **THEN** they bleed and are not poisoned
