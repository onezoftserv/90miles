# Design: al-alcance-del-dedo

## Reference games

- **Shattered Pixel Dungeon**, the one that lives on phones: while the hero rests, a touch of the picture only ends the rest (`CellSelector.select` hands it to `GameScene.cancel`), whatever is under it. Borrowed: asleep, the player's touch means one thing, whatever is under it.
- **Brogue CE** and **DCSS** take any key as "stop resting" (`rogue.disturbed`, `interrupt_activity`), the same rule that a computer has here.
- **Don't Starve Together**: a sleeper gets up with whatever would walk or act ([Sleep](https://dontstarve.wiki.gg/wiki/Sleep)). A server there never waits for a player, so it has nothing on two phones away at once.

## Decisions

**D1. Asleep, the frame asks before the glass does.** Attack and crouch are a gamepad's triggers, which `RestKeeper` does not take for a press, and a thumb that has not pushed yet sends nothing. So the finger gets the player up and goes no further, with two exceptions: a thumb on the stick stays on it, so that whoever lands and pushes walks at once, and the menu and the map open with the player lying down, as Esc and M do.

**D2. Whoever comes back reads first.** What the host said while this phone was stopped is still unread when it wakes. `PhoneCall` reads it, and with the host away it waits: nobody would answer a join, and the line was stretched to last. Once the host says that it is back, the phone joins again as it always did after so long, since its own line is as old as before. A friend who left first may not have heard it: their line was not stretched. They try once and read that nobody answers; their body still waits, and «Conectar» works once the host is back. When that first reading finds the line dead, the join waits for the end of the frame: the old run is freed there, and it would take the new one with it.

**D3. NetManager's own table.** It copies the lines as the program begins, before a phone's frame is there. The phone's words go into that copy, and out of it when the frame goes. The test reads what the join screen reads.

**D4. A line of its own for the first page.** The picture of the runner stays in "Controles", beside the ring. On the page it was one more button among real ones.

**D5. Under an open list, only what is held.** The glass has the hand, up, down and back there, and the line over the bag named use, hit and give. It says the name alone until the list closes. A computer's line stays as it is: its keys are always there.

## Left out

- With a dare already standing and a list opened over it, the dare's own line names use and give, which are off the glass until the list closes; after 5 s a hand is played with nothing at stake.
- A friend who left before the host did and comes back while the host is away does not wait: they read that nobody answers, and «Conectar» is there.
