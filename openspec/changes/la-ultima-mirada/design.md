## Context

`por-donde-viene-la-ola` made everything at sea come from outside the picture and leave to outside it, but for two fish whose way out ends a few tiles off, where the host takes them away.

## Reference games

- **Don't Starve Together** (wiki, "Ocean Fishes"; `docs/REFERENCE_DST.md`): a fish that gets away is a shadow that grows faint in deep water. Borrowed: that. **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** have no sea seen from above it with fish that leave.

## Decisions

- **D1. `CreatureArtEntry.deep_states`.** The states in which a creature goes for the deep are data beside its picture, as `under_water` is: the remora's `off`, the needlefish's `gone`. `CreatureMotion` counts the steps from the state's own clock (`CreatureBeats.state_s`), so whoever joins as it leaves finds it as far down as it is. Both states last longer than the 1.2 s that the six steps take. Rejected: letting the two swim out of the picture, which would be a change of the host's rule for a fish that does nothing more.
- **D2. The first board of the row.** The host lands the swell on the vessel, whose middle is not where the row's first board lies. The first board on the crest's side now rises as it lands, and each of the others as many pixels of its way later as lie between them.
