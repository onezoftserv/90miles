# Spec Delta

## ADDED Requirements

### Requirement: Gull feathers
Gull feathers (`plumas`, `docs/ITEMS.md` Materials: "Plumas de gaviota", "Gull feathers"; counted as "plumas" and "feathers") SHALL be a material with the tinder tag:
- One feather SHALL stand for the one tinder that the fogata (3 driftwood + 1 tinder), the fogatica (2 driftwood + 1 tinder) and the raft's tin stove (1 driftwood + 1 tinder) ask for, exactly as one dry grass does.
- A player carrying both feathers and dry grass spends whichever comes first in their strip.
- A feather SHALL stack to 10 and weigh 0.1. It has no use of its own, no harvest hold and no risk.
- Its text SHALL say, in the Cuban voice, that it lights but stinks: "Plumas de gaviota del farallón, secas y livianitas. Prenden como yesca, pero la peste a pluma quemá no te la quita nadie." ("Gull feathers off the cliff, dry and light as anything. They catch like tinder, but nobody's getting that burnt-feather stink off you.")
- It SHALL have its own 16×16 icon (art-pass "Item icons" and "Item icons read at a glance").

A lone player lights fires with feathers as a party does.

#### Scenario: Solo, a fogatica lit with a feather
- **GIVEN** one offline player on rock with 2 driftwood and 1 gull feather, no dry grass and no lighter
- **WHEN** they hold the fogatica's ground craft for its time
- **THEN** a fogatica stands lit where they stood, and the driftwood and the feather are spent

#### Scenario: A feather is tinder for the bench's fire
- **GIVEN** a solo player at a workbench carrying 3 driftwood and 1 gull feather
- **WHEN** the bench's recipe list is read
- **THEN** the "Fogata" row's tinder line reads "1/1 Yesca" and is not dimmed

#### Scenario: The feather's numbers
- **WHEN** `items/plumas.tres` is read
- **THEN** it is a material tagged as tinder, stacks to 10, weighs 0.1, has no use, and its icon is 16×16
