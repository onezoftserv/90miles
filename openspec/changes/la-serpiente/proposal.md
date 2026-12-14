# Proposal: la-serpiente

## Why

`docs/BESTIARY.md` row 23 lists the sea snake: "Far reefs, `hidden_ambush` in coral, 25 dmg poison over 60 s; antidote = aloe + noni. Striped like a warning. It is a warning." No creature on the reefs poisons, so noni (which already clears poison) has no reef threat to answer, and the far reefs have nothing the near ones lack but more of the same.

## What changes

- New creature `serpiente` (`resources/creatures/serpiente.tres`): the moray's brain (`HIDDEN_AMBUSH`), hidden in CORAL on REEF islands 4 and 5 only (`island_indices`), 1 to 2 a reef. A light bite (3) after a 0.8 s tell, then its venom: POISON, 25 health over 60 s, through `contact_effects`. 30 s back in its hole after a bite.
- `HiddenAmbush` bites through a new `CreatureWorld.bite`: a creature with `contact_effects` gives those in place of the bleeding; the moray (none) still bleeds as before.
- Noni already clears POISON (`CURE_STATUS`); aloe does not. The hint says so.
- Art: the moray's seven frames recoloured into grey-blue and indigo bands (`serpiente.png`, `serpiente_frames.tres`, a `creature_art.tres` entry), and a field note (apuntes) that marks its coral.

## Capabilities

### Modified
- `creatures-ai`: "The sea snake".

## Impact

One creature `.tres`, its art and note; `HiddenAmbush._bite` and `CreatureWorld.bite`. No new sync: the creature replicates like the moray.
