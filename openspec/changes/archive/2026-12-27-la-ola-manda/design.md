# Design

## Decisions
- **Only the swell, and only for the loose.** The rule that the newest call has the row for 3 s is right for a fin, a squall and a rock: each is called 5 s ahead or more, and answered in a second. A swell is the one danger answered at the very moment it lands, by holding on. Whoever is tied, or swims, has nothing to hold, so for them the newest call goes on as before.
- **1.5 s, in data** (`crossing_text.tres`, `grip_s`): the time in which every call was already promised to be readable. A call made 4 s before the wave has 2.5 s of its own first.
- **What is called within 3 s of the wave waits for it.** Shown for a second and taken away again, neither would be read. A rock or a fin called 2 s before the wave has 3 s left as it passes, which is enough to answer it. With a hole or a rock that hit to tell first, it has the last 1.5 s.
- **What is said once starts its time then.** A hole that opens, a rock that hit, a fin at a friend's board and a squall on a vessel it throws nobody from are up for 3 s and gone. Covered by the wave they would be lost, so their 3 s are counted from its landing, and they leave the last 1.5 s to whatever lands next. It is worked out from the plan each time, so there is no state to keep. The cutter's call needs none of it: no swell is rolled from its call to the end of its pass.
- **Whoever lies there with no strength reads as before.** They cannot hold on, and only warn the rest.
- **A bolt in the water leaves the lesson unsaid.** If the mast is struck later on the same crossing, "get down" is still to be said. After it, a bolt in the water is no news.

## Solo
Each rider reads their own row from what their own peer has. With one player offline it is all the same, and the lone player is the one it helps most: nobody else can haul them out.

## Reference games
- Don't Starve Together (wiki: "Hound/DST", "Waves"; `docs/REFERENCE_DST.md`): a pack is announced by growls that grow louder until it is there, and nothing said later hides them. Borrowed: what is about to hit has the end. No danger of its sea is answered by holding on, so there is no more to compare.
- DCSS keeps danger on a channel of its own (`message.h`, `msg_channel_type`; `MSGCH_DANGER`). Borrowed: not every line weighs the same. Rejected: a key to go on, because the sea does not wait.
- Brogue CE stops what the player does when something new threatens (`rest`, `disturbed`). Rejected here: the newest thing is not the most pressing one.
- Shattered Pixel Dungeon has turns and a log (`GLog`), so nothing is said over anything else. Nothing to borrow.
