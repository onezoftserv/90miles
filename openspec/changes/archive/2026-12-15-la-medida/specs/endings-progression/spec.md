# Spec Delta

## ADDED Requirements

### Requirement: The between-runs layer is held to a measured band
The run bot's table SHALL measure difficulty with a careful player who knows only what it has seen (`--policies=attentive --sight=11`), over run seeds 1 to 20, solo and with four players. With nothing carried between runs that player SHALL win 35% to 55% of runs; at Experiencia level 0 with every keepsake opened (the Medalla and the Nudo chosen), every skill carried to its cap and every boost at its top rank (`--meta=0`) it SHALL win at most 65%. The novice SHALL win at most 15% with nothing carried. The permanent layer is held to that band by these numbers: carried skill XP never lifts a skill past level 2 (`experiencia_tuning.tres` `carry_cap_level`), the Nudo del pescador cuts rock and debris damage to the raft by 15%, and Pomo de agua, Soga and Cuero curtido have one rank each (Aguante two, Chispa one). Experiencia levels themselves are not held to a win rate: a level is gained per lost run and two are lost per landing, so a player settles where they land about one run in three. With exactly 1 player the same holds.

#### Scenario: A veteran's solo run
- **GIVEN** exactly one player offline at Experiencia level 0 whose profile owns every boost at its top rank
- **WHEN** the run starts
- **THEN** they carry 1 rope, 1 rain cup and 1 flint and steel, their thirst drains at ×0.95, and their downed timer is 20 s longer

#### Scenario: Carried skills stop at level 2
- **GIVEN** a profile that carries 500 Pesca XP
- **WHEN** a run starts
- **THEN** Pesca starts at 30 XP (level 2), and practice that run goes past it

#### Scenario: The knot
- **GIVEN** a raft whose living rider carries the Nudo del pescador
- **WHEN** a rock hits it
- **THEN** the raft takes 85% of the damage it would take without the knot
