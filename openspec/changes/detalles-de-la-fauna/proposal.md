## Why

`docs/BESTIARY.md` promises answers to three sea creatures that the game never gave: aloe on a jellyfish sting, a torch held away as the needlefish's decoy, and a bloom that Navegación sees early.

## What Changes

- Sábila also cures the sting (Picao). An effect line too long for the notice row names one cure, the one its taker has first, and "y más".
- A lit light held aboard away from the stove draws the needlefish's leap, which then hits nobody.
- With a navigator aboard, the crossing HUD calls a bloom about ten tiles before it comes in, and on which side.
- Dropped, with the reason in the bestiary: the remora at the fishing lines, the bloom's paralysis, the scorpion in the boots.
- **Solo:** all three work with exactly 1 player, offline. A lone rider holds the torch or is the navigator; without either, putting the stove out and steering when the bloom shows still answer.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "The needlefish's decoy" and "Aloe on a sting".
- `crossing`: ADDED "A bloom called early".

## Impact

`light_leap.gd`, `drift_field.gd`, `crossing_hud.gd`, `effect_line.gd`, `aloe.tres`, their words. No new message: the called bloom travels in the creature's synced state.
