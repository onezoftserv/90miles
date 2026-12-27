## 1. Hearing it

- [x] 1.1 `PlungeWatch` and `BodyWater.of`: who is on the way into the water, and when each peer's own drawing has them through it. `SeaSounds` (a rider's fall), `WorldSounds` (the own player swept by a swell), `HandSounds` (off a cliff).
- [x] 1.2 `SeaSigns`: what is thrown over, and what had no room, plops as it lands and where; what a rider held after their splash.
- [x] 1.3 Sharks: `CrossingSharks.stands_in`, the rush as it is drawn, `jaws_snap` for whoever is bitten in the water; the four sharks' data; a bite nobody sees drawn.
- [x] 1.4 `WorldSounds`: each domino tile as it is slapped down.
- [x] 1.5 `PatrolCues` and `CompanySounds`: whoever is drawn on their feet wades, and nobody strokes in the air.
- [x] 1.6 `PatrolCues`: a stride is forgotten after a stop, so a fast screen hears the steps.
- [x] 1.7 `WorldSounds` and `TideKeeper.coming_flood`: the tide as it starts to come, by the greatest that comes, once.
- [x] 1.8 The recipes of `flare_throw` (its thump at 0.35 s) and `tide_surge` (a tone that climbs an octave), rendered beside the old ones, looked at and measured over the sea (design, "The two recipes").
- [x] 1.9 A second look: one sound for a cliff gone over with crouch held, for a swell that breaks the raft and for the bite that ends a run; no step from whoever stands still in the shallows; a wet step as loud as a stroke near a patrol; a shark killed in its pass is over (design, D3, D4, D9, D10, D14, D14b).
- [x] 1.10 A third look, by another thread's reader: the tides of a bar left behind are not heard at sea, and the tiger turns and goes as the small shark that stood for her is killed, in the drawing and by ear.

## 2. Checks

- [x] 2.1 `test_cuando_toca_el_agua_solo.gd`: at sea, one offline player, and friends in one session with no network; drawn and not drawn, nothing twice, nothing changed by listening.
- [x] 2.2 `test_cuando_toca_el_agua_isla_solo.gd`: the same ashore: cliffs, the shallows, a shark's strike, the dominoes, the shipped flare, the tide, the king tide and the last bar.
- [x] 2.3 `test_cuando_toca_el_agua_net.gd`: a host and a guest over localhost: a fall, a swell that takes both, a thing thrown over, a shark that bites the guest, a wader, a cliff with and without crouch held, and the flood.
- [x] 2.4 Older tests that held the old moments say the new ones, with the date and the reason beside each.
