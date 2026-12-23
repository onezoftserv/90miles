## Context

The host steps a friend's body once per intent that has come (`PlayerNet._step_host`, up to 8 a frame). On an uneven line that is none for some frames and then several. `sin-brincos` draws everything on a client by the host's clock, faithfully, so the other clients see the same stops and leaps the host has.

What the host sees of a friend, three copies, one friend on each of these lines and another on `casa` (`tools/net/bad_line.py --party 3 --acts walk`; the lines are in `sin-brincos`'s design.md), before → after:

| the friends, seen by | the line | leaps a minute | the longest stop, ms | standing still by mistake, ms a second | behind their steps, ms |
|---|---|---|---|---|---|
| the host | movil | 6.5 → 0 | 150 → 0 | 11 → 0 | 65 → 90 |
| the host | cuba | 28 → 2.2 | 320 → 101 | 35 → 4 | 95 → 125 |
| the host | mala | 124 → 17 | 523 → 200 | 132 → 14 | 135 → 170 |
| the other client | movil | 0 → 0 | 99 → 0 | 6 → 0 | 125 → 100 |
| the other client | cuba | 11 → 0 | 271 → 84 | 35 → 10 | 145 → 130 |
| the other client | mala | 13 → 11 | 431 → 283 | 46 → 90 | 210 → 190 |

On the worst line another client sees a friend stand still for longer than before (90 ms of each second, not 46): their steps cross two lines there, and the figure is drawn 20 ms nearer the truth than it was.

The friend on `casa` counts in the host's rows, so these are the average of a good line and the bad one.

## Decisions

- **D1. The number of a step is its time.** Intents are numbered one by one and made one every sixtieth of a second, so step 600 was made at second 10 of the friend's own game. The host and the other clients already know the last number the body has taken (`net_ack_seq` travels to all). A clock like `HostClock`, one for each friend, turns that into when to draw it. Nothing new is sent.
- **D2. The body does not wait; the figure does.** The other way is to hold a friend's steps on the host for a moment and take them evenly. That fixes every screen at once and is less code, but everything the friend does would come that much later (0.03 to 0.1 s on lines where a press already takes 0.1 to 0.3 s). What they feel in their hands matters more than how the others see their legs.
- **D3. `drawn_off` on the host only.** There the body's place is what every rule reads, so it cannot be moved for the eye. On a client the body itself is what is drawn, as before.
- **D4. As near as it can be.** The host hears of the steps every frame and not every 0.05 s, so its clock may stay a frame behind on an even line (`least_s` 0.02 s).
- **D5. Whoever is carried is drawn by the host's time.** Down and dragged, led by a soldier or cut off, a friend makes no steps and the host moves them.
- **D6. Steps that stop for 0.4 s are a line that is cut.** The figure goes to where the body stands, which is where the host can reach it; on a client too, told by the host's steps since the last of theirs, so its own line does not matter. It had gone on for half a tile along its way (`SnapshotInterpolator.CARRY_ON_S`, which hides the short stops), and it is let back without turning round or walking.
- **D7. The steps of a cut tell no time.** The host runs through what it missed at eight steps a frame, and after 2 s a friend's own player stood still besides. Drawn by the number of the step the figure fell behind and then leapt up to three tiles. While the backlog of any cut over 0.4 s lasts it is drawn with the body, and the friend's clock starts again after it.
- **D8. Steps may be lost for good.** A phone whose game hitches never makes the steps of the hitch, so its count is late from then on and the figure is drawn ahead of the body. A friend's quickest step is looked for in the last one to two seconds, not two to four, and a clock that is past all it has heard goes back at half pace, not a tenth. After a hitch of 0.3 s the figure is right again within two seconds.
- **D9. What is in the hand goes with the hand.** The flame of a lamp or a torch, its pool of light and the hole it makes in the night are drawn with the figure; the light's node stays on the body, because the raid and the patrol read it. The camera of a dead host who watches a friend goes with the figure too, or the whole screen would stop and leap. Their steps are heard where the figure is too (`CompanySounds`), one a stride and not three together. What they drag stays at the figure's heels: only its icon goes, and its place stays behind the body for the rules.
- **D10. What is let back is no walk.** A figure that had gone on past the place where its friend stopped comes back to it, a pixel or five, and the look, which reads a walk from where the figure is drawn, turned them round: one stop in thirty on a phone's line, one in ten from Cuba, left with their back to whoever they had walked up to. `NetMotion.let_go` adds up all that was let back, and the look takes it off before it reads. Reading the body instead was rejected: their legs would stop in every gap of the line. A soldier on a client's screen is read the same way, and standing he is drawn looking where he sees (`Creature.facing`): with his back drawn to a friend he was looking at, up to one stop in seven from Cuba, they would walk into his sight. An animal is read the same way (`CreatureMotion.walked`): a dog that stopped on a client's screen slid back up to seven pixels with its legs going.

## References

- **Shattered Pixel Dungeon** (`CharSprite.move`, `PosTweener`): the hero's place changes at once, the sprite walks there at its own pace. The same split.
- **Brogue CE** (`Recordings.c`, `recordKeystroke`): a run told as its keys in order can be played at any pace. Borrowed: the count of the steps is the time.
- **DCSS**, the web version (`tileweb.cc`, `TilesFramework::_send_player`): whoever watches sees the turns as they come, a leap each. Rejected.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, hosting): other players glide between the places the server tells. We draw them by their own steps instead, because our host is a player too and looks at the same screen.
