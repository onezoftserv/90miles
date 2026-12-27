## Why

Since the falls, the bites and the thrown things are drawn as they happen (del-agua-a-la-balsa, el-sol-no-perdona, la-gente-tambien), the ear is ahead of the eye or behind it. A body takes a quarter to more than a third of a second to reach the water, and its splash is heard while it is still in the air. So is the plop of a thing thrown over the side. One shark warns twice, once for the pass and once for the animal that stands for it, and no shark has jaws: only the hurt is heard. The dominoes clack on a clock of their own while the drawn hands slap in silence. A flare is seen to land at 0.35 s and heard to land at 1.22 s. Whoever walks in water to the knee is heard swimming. And the tide speaks as the water arrives, when it has been creeping up the sand for six seconds, and on the day of the king tide it says two things at once.

## What Changes

- **A fall is heard as the body reaches the water**, for one's own and for friends', off a raft, off a swell and off a cliff. Each fall is heard once, drawn or not.
- **A thing that goes over the side plops where it lands, as it lands.** What was caught in the air never fell in.
- **One shark sounds like one**: a fin, the rush as it is drawn, and jaws that shut on whoever is in the water. A bite on the hull has the hull's own sound.
- **Each domino tile is heard as it is slapped down**, and none between.
- **The thrown flare lands with its picture.** Its recipe is retimed.
- **Whoever wades walks.** The steps are wet and go by turns, one foot and the other. Where they are too deep to stand they swim, as before. The patrol hears them exactly as far as ever.
- **The tide is heard as it starts to come**, once, and by the greatest that comes: the great tide speaks in place of the day's. It has a low tone of its own that climbs an octave.
- **On a fast screen one's own steps are heard.** This was found on the way: at 75 pictures a second and more, the listener forgot the stride between two steps of the simulation and nobody heard their own feet.

No new sound: every one is of the bank, and two recipes change.

## Impact

- Specs: `audio` (three requirements added and nine older ones brought up to date) and `guardacostas-stealth` (Pisadas).
- Code: `SeaSounds`, `SeaSigns`, `WorldSounds`, `CreatureSounds`, `HandSounds`, `PatrolCues`, `CompanySounds` and their tunings; a small helper, `PlungeWatch`; a public read each in `CrossingSharks` and `BodyWater`, the fall of one who goes off a cliff with crouch held drawn by `BodyWater`, the killed shark of a pass laid on the water by `CoopSession.draw_kill` (both as the art spec already asks), and one more key in what `TideKeeper.coming_flood` answers. The data of the four sharks. The recipes of `flare_throw` and `tide_surge`.
- Nothing in the simulation, the saves or the network changes, and nothing that a creature or a guard hears.
