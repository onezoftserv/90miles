# Proposal: la-cuera

## Why

The wetsuit top carries a `CORAL_DAMAGE ×0.5` modifier since content-batch-4, and `TASKS.md` waits on "coral cuts" to exist. They do now: the reef shallows hold urchin fields (`los-erizos`) and buried stingrays (`lo-que-se-pisa`). Nothing reads the modifier, so the wetsuit's one protection is a lie on its card.

## What changes

- A cut a STATIC_HAZARD gives a player standing in the water (shallows included) is a coral cut: its damage is multiplied by the CORAL_DAMAGE modifiers of what the player wears (`StaticHazard.coral_factor`). The wetsuit halves it. The bleeding or venom that comes with it is unchanged. A sting on dry ground (fire ants on the dune) is no coral cut.

## Capabilities

### Modified
- `crafting-inventory`: "The wetsuit against coral cuts".

## Impact

`scripts/ai/static_hazard.gd`. No data change: the wetsuit already holds the modifier.
