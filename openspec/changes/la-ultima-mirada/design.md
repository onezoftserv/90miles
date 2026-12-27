## Context

`por-donde-viene-la-ola` made everything at sea come from outside the picture and leave to outside it, but for two fish whose way out ends a few tiles off, where the host takes them away.

## Reference games

- **Don't Starve Together** (wiki, "Ocean Fishes"; `docs/REFERENCE_DST.md`): a fish that gets away is a shadow that grows faint in deep water. Borrowed: that. **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** have no sea seen from above it with fish that leave.

## Decisions

- **D1. `CreatureArtEntry.deep_states`.** The states in which a creature goes for the deep are data beside its picture, as `under_water` is: the remora's `off`, the needlefish's `gone`. `CreatureMotion` counts the steps from the state's own clock (`CreatureBeats.state_s`), and whoever joins as it leaves finds it gone already. Both states last longer than the 1.2 s that the six steps take. The whale's `dive` is the third: its last picture, the flukes, comes at 1.5 s of its 3 s, so its steps wait for it (`deep_after_s`) and are 3 px each (`deep_px`), which puts all of it under by the fifth. Rejected: letting the two swim out of the picture, which would be a change of the host's rule for a fish that does nothing more.
- **D2. The first board of the row.** The host lands the swell on the vessel, whose middle is not where the row's first board lies. The first board on the crest's side now rises as it lands, and each of the others as many pixels of its way later as lie between them.
- **D3. Quiet for 1.5 s.** The fall, the plunge and the head coming up take 1.2 s and a change float 1.4 s. `MeterVoices` counts the time in the sea from the rider's own state (`Crossing.rider_state`), because the body's swim comes a frame later than the blow. What was due is said after. Rejected: moving the bubble elsewhere for that time, since any place near the raft hides what is happening there.
- **D4. `PlayerLook.off_of(body)`.** One answer for how far a figure is drawn from its place: `DragLook.off_of`, the hull's `beside_px` and the way over the side (`BodyWater.lag`). The ride (`ride_px`) keeps the sea's own rise out of it, or every word aboard would bob.
- **D5. A shark at sea is never watched.** Its states say nothing there: the crossing moves it by hand and `CrossingSharks` draws another. The note is still written of a shark ashore. Rejected: counting without the scrap, which would write a page in the middle of an attack.
