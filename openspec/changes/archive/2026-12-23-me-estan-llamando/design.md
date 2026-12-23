# Design

**Reference games.** Shattered Pixel Dungeon saves the run when the app is left (`GameScene.onPause`) and is played alone: `con-los-dedos` already does that. Brogue CE and DCSS have no friends to keep waiting. In Don't Starve Together the server goes on without whoever left and their character is gone from the world until they join again (wiki: Dedicated Server; `docs/REFERENCE_DST.md`). Borrowed from none of them: nobody chooses to be called in the middle of a chase, so the body stays and is left alone, as `coop-networking` already decided for a dropped line.

**D1. Away is dropped, said earlier.** Every rule for a dropped player's body is there already: creatures and patrols leave it alone, friends can drag it to the raft, it holds no raft for more than 30 s and no summary for ever. So a phone that leaves puts its player in that state at once instead of after 15 to 30 s of silence, with 180 s on the clock instead of 90, and one more synced yes-or-no so that the others read why. 90 s is for a program that crashed and starts again; a call takes longer.

**D2. A new line after 8 s.** ENet asks a peer that does not answer again after twice as long each time. After a call of T seconds the host's next question may come up to T seconds later, and everything said since waits behind it: the run would look alive and answer nothing. Joining again takes under a second between two programs on one machine, plus the island on a slow phone. Below 8 s the old line catches up sooner than that. It joins once, not again and again, through the join screen, which says how it goes and keeps the address. `vuelve-a-entrar` rejected joining without asking because it would loop on a host that has closed; one try does not.

**D3. The host's friends keep the line.** They cannot join again while the host's program is stopped, so here the line is kept: on both ends ENet's timeout is stretched to 540 s before the silence begins, and for as long again after it, because the last question asked during the call may still be out. Measured with calls of 5, 40 and 100 s: the friends' first word arrives in the first frame after the host is back, and the line holds.

**D4. A window over the run.** What a friend asks of the host during the call (a craft, a trade, a word) would be asked again only after twice as long, and hold back all that is asked later. So the window covers the run and nothing can be asked. It has a way out after 5 s, which no key pressed by habit takes: the button has no focus until somebody looks for it.

**D5. Said in the last frame.** Android tells the program that it is being stopped and then runs no more frames. The message is handed to the network and sent at once (`NetPeers.send_now`). If that one message is lost on the way, all is as before this change: a silence, a drop, and a way back.

**D6. Which leaving counts.** Only the game being stopped (`NOTIFICATION_APPLICATION_PAUSED`). The notices pulled down, a volume bar or a permission question take the focus and stop nothing.

**The time of day** measures the call: a phone asleep stops every other clock.

**Solo.** Nobody is told, no window opens and nothing joins anything: the run is written and waits in its menu, as `con-los-dedos` left it. A test with one player plays a call of ten minutes.
