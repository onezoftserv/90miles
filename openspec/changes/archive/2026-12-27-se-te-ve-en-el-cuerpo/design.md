# Design: se-te-ve-en-el-cuerpo

## How it was looked at
Four finders played the running game on 2026-12-22, two alone and two in pairs, and looked at the film frame by frame. The twelve faults here are theirs, each with the film it was seen on. Every fix was filmed again with the same seed and the same keys. `docs/art-pass/se-te-ve-en-el-cuerpo/antes-y-despues.png` has three of them: the drag, the giving and lying in the sea.

## References
`reference/` is not in this copy of the project, so the three roguelikes were not read again; what is said of them comes from the earlier designs in `openspec/changes/`. Ideas only, in our own words.

- **Shattered Pixel Dungeon** (`sprites/CharSprite.java`: `flash`, `turnTo`, `operate`, `link`): every loss by a blow whitens the figure for an instant, whatever its size, and whoever acts on something turns to it first. Borrowed, both: no blow is too small, and giver, thrower and catcher turn. Rejected: `link` puts a character on the map to a random side; ours keeps the side it fell to.
- **Brogue CE** (`flashMonster` in `Combat.c`): the flash grows with the blow and has a least strength, so a small one is still seen. Borrowed as the rule that a pinch of 2 shows; our edge and bar already grow with the loss.
- **DCSS** (hit animations in tiles): the flash is a layer on the struck cell. Rejected: ours is on the body, which moves.
- **Don't Starve Together** (the project's notes, `docs/REFERENCE_DST.md`; the Shipwrecked hurricane season there): strong wind changes how fast one walks and does not walk for them. Borrowed as the look: who presses nothing stands. Its notes say nothing of how giving, dragging or lying in water is drawn, so nothing is borrowed there.

## Decisions
- **D1, a blow is told from a drain by its size and by what came before, and teaches nothing.** `MeterWatch` took a second squeeze for a rate it knew. A hit no longer writes a rate, and the margin (`HurtCueTuning.blow_margin`) lies under the least any creature takes at once. The test reads the creatures' own data, so a new one with a smaller bite fails it. While the body rests an update holds a second of the night, so there the margin is larger.
- **D2, the body leads and the blade follows.** Somebody mid-swing whitens and never blinks out; when the blow takes the body's pose, `SwingArc` ends in the same frame. Rejected: hiding the blade with the body, which reads as a swing that was lost.
- **D3, the light of who dies is kept, not lit anew.** `NightDarkness` keeps the last circle of its own player: whole until the closing circle has shut when nobody plays on, in steps over `last_light_s` when others do. `hides()` reads the same circle, so a name over somebody is judged by what is on the screen.
- **D4, lying water is its own node.** `LyingWater` covers the figure by three depths, legs, chest and chin, because the lying picture has its face in the lowest rows and one straight line would drown it. The tide goes over it at a fixed pace of whole pixels. That pace is for a shore: off a vessel it goes in and comes out at once, or one hauled aboard lay cut off by a water line on the planks for a second. It reads the ground under the figure, not under the body, which D6 may have a tile apart.
- **D5, the gap is closed in the tool.** `tools/art/poses.py` draws the neck and the shoulder, and the sheets are rebuilt from it. The fall slides as it turns (`PlayerPose.FALL_SLIDE`), so its last picture has the head where the lying one has it. Companions fall by the same numbers.
- **D6, who is dragged is drawn behind, and is not moved.** The simulation brings the body to half a tile from whoever pulls. `DragLook.behind` draws the figure 16 to 24 px off, by the side, and the name, the rope, the furrow, what is given to them and all that is said, written, marked or offered over them go along (`DragLook.off_of`). Rejected: a longer stop in the simulation, which would change the reach of every rescue.
- **D7, giving is told, because nobody else can know it.** The hold runs on the giver's own screen and reaches the host only when it is done. `Giving` tells the start and the end, checked by the host, and drops a hold that is too old by itself, so a friend whose line falls never stays with an arm out. It lives with the session (`IslandTravel.SESSION_NODES`): the first film of it showed that landing on an island freed it on every guest. Rejected: a row more in the synced state, sent all the time for something that is seldom.
- **D8, what is held out is drawn over whoever takes it.** One who lies with their head to the giver hid the bottle, which is what the picture is about.
- **D9, an animal gets it at a press, and a companion at the end of a short hold.** No hold was added, since it would change the time a feeding takes; it is seen for `HANDED_S`.
- **D10, wind is worked out and not sent.** `WindStance` takes the push of the weather, which every peer has, out of the motion it draws. A friend seen over the network comes on in bursts, so up to half a second of push may come late; for one's own body, which is known to press, almost none.
- **D11, a throw turns the thrower.** The arm's vector was cut at exactly the length that turned the body, and rounding lost three in ten.
- **D12, no bush over a floor.** The cover asks the terrain whether the cell is indoors, as rain and wind do.
- **D13, who had the rope has it still.** Only the host is told who drags; the others see it by whom the body comes to. They asked that afresh every frame and within 8 tiles, but a drag has no such limit and the puller walks twice as fast as the body: after four seconds the rope was gone on every guest's screen, a friend beside the way took it for a moment, and a late word of the host's took it from the hands. Now it changes hands only when the body has gone a tile another way, straight toward somebody else. Rejected: sending who drags, a row more in the synced state for what the way tells.
- **D14, a swing takes the hands from the rope.** Nothing refuses a blow to whoever hauls, so the choice was a blade with no arm or an arm with no rope for a quarter of a second. D2 decides it. A heavy find is the same.
- **D15, one who is raised in the water is a swimmer before their state says so.** A lying body takes no steps, so its state is that of dry ground, and stays so for a round trip once it is up. `BodyWater` remembers that it lay in the water until another state, or dry ground under it, comes. Rejected: setting the state as they are raised, which is the simulation's.
- **D16, down by either word.** Who joins has the meters with the body, and the body's own flag some frames later. The drawing takes either (`BodyLook.is_down`); at every other moment the two change together.

## Alone
All of it works with exactly 1 player, offline. Dragging, catching and giving to a player need a second one; what a lone player has of them is the companion and the animals they feed, and the ball that comes back to their hand.

## What is left as it is
- A companion who dies in the water lies on top of it (`tasks/se-te-ve-en-el-cuerpo.md`).
- The ball that is caught for an out (`AlBate`) comes with no side, so the catcher does not turn.
- One raised at the edge of the beach, their body on the sand and their figure still over the water, sits up there before the figure comes back to its place, a third of a second.
- A first loss by drowning that the network holds up for more than 0.15 s reads as a blow.
