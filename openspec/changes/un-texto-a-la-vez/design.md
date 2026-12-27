## Context

Each text of the HUD has its own watch, and until now each decided alone when to speak. Some looked for a bubble over the player's head, none for an open talk. The notice row had ranks (`en-la-mala`) and one slot, and gave a covered line what was left of its time.

## Decisions

- **D1. Most of its time is half.** A covered line that was up for half of its time or less comes back whole; one up for longer was read. The first half is the reading for most lines, whose time is generous, and a line that comes back after it was read is the repeat the readers complained of. Under the shell's fade the row's time stands still, for 6 s at most, so a fade that never ends cannot keep the row.
- **D2. One question, asked by each watch.** `OwnVoice.busy(session, peer)` says whether a talk is open or a bubble is up on this screen. It keeps no queue: each watch already knows whether its news still holds, and asks again next frame. A queue would have to know when each kind of line goes stale. The talk panel answers from a group, so the watches do not know the panel.
- **D3. What cannot wait.** A creature that can hurt, a meter at its lowest step or draining the health, bleeding, poison, sunstroke, the king tide, the way out of a cave, the last tide, the hurricane warned and begun, a hat a squall takes within 15 s. The own smoke that draws the guard (`LureWatch`) keeps its place too: it is a danger. A burn and a sting wait: nothing is lost in ten seconds.
- **D4. Sounds do not wait.** The rumble of a squall or a norte plays as it comes; only the words wait.
- **D5. Old news.** A landing line is dropped after 90 s, a forecast once the squall is here, a norte level once a higher one came. Everything else speaks of what is true when it is said.
- **D6. One boat calls, the next agrees.** Each client's boats ask each other (`PatrolLook.GROUP`), so nothing is sent. The second says it is the same once an island, or the joke would be the new repeat; a third boat, or a second level, is silent on the others. And only in the same breath, 15 s at the most: a minute later nobody knows what the other boat said. A boat that lands its squad for the level's sweep says the level's own line as it does, because that line announces the search.
- **D7. The guard back at sea: rule and words together.** The flag that hides a launch and the notice are one, so both wait the 20 s. Keeping the rule at the old moment would have made the notice a lie. It is a small kindness to the player: 20 s more to leave. The sound of the sea shutting moves with them: at the squad's return the boat's own all-clear is heard, as after any other landing.
- **D8. The start of a crossing.** The Stream's line keeps its clock and the cutter's warning starts its own after it. `Crossing.entered` says when a peer knows the plan and the sea; before that the HUD opens with nothing, because for one frame it showed the cutter's line of a crossing that was about to be the Stream's. A client waits for the host's word on who holds the course.
- **D9. The course held again** has other words only when the navigator had been off the raft. When the wrong wind let go and came back, the first words are right.
- **D10. The Stream's prize is told by the rise that reaches it**, not by the level: Caridad's lesson lifts two levels at once and may jump over it.
- **D11. The norte's grey sky waits for the rain to stop.** Nobody misses the still in a downpour. By night it has three ways of its own (`de-noche-no-hay-sol`, which came into the game first); the lines of the other levels name no sun and serve at any hour (`propia_norte_2_4` to `_6` were read and stay, by day).
- **D12. A burn by night has three ways, not two**: every wound has at least three (ui-shell "Spoken meter lines").
- **D13. The arrow's lesson** counts runs in which the player reached a second island, from their own profile. In a run it is told once; that is kept in the HUD and not in the saved run, so a run taken up again tells it once more, which helps after a week away.
- **D14. The encounters are named as they come.** They were left without a line on purpose, with a sound alone. But the sound says that something is there, not that it can be helped, and the first words anybody read were that they had lost him. Each line now says what it is and what to do: get close and take it.
- **D15. Who can be off the bank at the last tide.** The water floats a raft off with whoever is aboard, alone or with friends. They read the line on the raft, so it says "I" and "row", and offers no choice between the raft and the water.
- **D16. Hints that anybody can find** name nobody the player may not have met: "a fisherman", "the captain". Ramón's boat keeps his name on the coast cay, where the boat's own name is his.

## Reference games

From our own notes; nothing new was read.

- Don't Starve Together (`docs/REFERENCE_DST.md`, "Inspect" lines, wiki *Quotes*; hound waves, wiki *Hound/DST*): a character's own short lines change with the state of the thing and the phase of the moon. Borrowed: words by hour and sky. Its warnings speak at once and more than once. Borrowed: a danger does not wait; rejected: saying it several times, because our lines stay up to be read.
- DCSS (noted in `en-la-mala`): message channels, a danger above a plain line. Kept, with the time a line needs as the thing the rank protects. Its log, where nothing is lost, is rejected again: we have one row.
- Shattered Pixel Dungeon and Brogue CE (noted in `en-la-mala` and `letra-clara`): text goes to a log and the player scrolls back. Rejected for the same reason: in real time nobody scrolls, so what matters waits for its moment.

No code or text was taken from any of them.

## Risks

- A player who talks for a long time hears less of the weather. The weather window and the sounds go on under the talk.
- A new watch may forget to ask `OwnVoice`. Its comment says who asks, and the spec lists what waits.
