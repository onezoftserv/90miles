## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). Of the animals the findings say: they moved like cut-outs. Feet stepped at one rate at any speed, so a slow crab skated and a fast dog floated. On a guest's screen every body went in hops, ten a second. A pack of crabs moved in step. The warning before a bite was an icon that floated over the animal while its body stood still, and the bite was a stretch of the picture that reached nobody. An ambusher's head stayed frozen on the water after its bite. Birds changed from standing to flying in one frame, 15 px higher, and hung still in the air. A killed animal was gone in the frame it died, with a puff in its place.

## What Changes

- **Feet that push the ground.** A walk shows its next picture every so many pixels the drawn body goes, on the host and on a guest's screen alike.
- **No hops on a guest's screen.** Animals, companions, soldiers and their dinghy glide between the places the host sends.
- **Each animal in its own time.** Two crabs side by side are never in step; a resting one holds still, looks, and holds still again.
- **The body gives the warning.** The land crab raises its claws and opens them; a rat, an iguana and a dog crouch and draw back; the crocodile, the moray, the boa, the sea snake and el Viejo come out in steps with the warning itself. Where a body cannot say it alone, a small mark stands over the head, yellow then red. When the warning starts, how long it lasts and what it means do not change.
- **A bite reaches the one bitten**, on the frame the damage lands, jaws open; then the body goes back to its place. An ambusher sinks and is a hiding place again, paler while it rests.
- **Birds take off, land and dive.** They crouch, climb in a curve, beat their wings on the way up, glide in between, go round slowly over their prey, stoop as their warning fills, dive to the water and come out of the splash.
- **Starts and stops.** A fright holds the body for a hop before it runs; a run that stops skids with dust; a sleeper lies down and gets up.
- **A blow pushes the animal back**, and **a death is seen**: a white instant, a hop away from the blow, on its back, a moment on the ground, gone in three steps. A shark turns and sinks. A boss takes a second and a half.
- **The small animals of the beach**: the crab has pictures of its own and digs in; the gull flies out of the picture and comes back to land.
- New pictures: the land crab's warning and pinch, the small beach crab, the clouds of mosquitos and jejenes, and one small sheet of dust, splash, ring and skid.

## Impact

- Specs: art-pass ("A creature anticipates and recoils" and "Drawn creature tells" modified; nine requirements added).
- Code: new `CreatureMotion`, `CreaturePace`, `CreatureBeats`, `BirdFlight`, `DrawnGlide`, `GlideParts`, `CreatureMotionTuning` (`creature_motion_tuning.tres`), `FallenLook`, `BeastFx`; `CreatureLook`, `CreatureTell`, `CreatureArtEntry`, `WildlifeCritter`, `SquadLook`, `CompanionBody` and the marks that stand over an animal changed; two lines in `CoopSession.draw_kill`.
- Art: `beats.py` and `beats.txt` in `tools/art`; `creature_art.tres` holds each animal's stride, warning, reach and death.
- Drawing only: no animal's place, speed, reach, sight, bite, health or time changes, and nothing new is sent.
