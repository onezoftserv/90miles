## Why

`que-se-vea-el-pescao` was read against the game once more after it went in, and nine things held. This mends eight of them; the ninth, two prompts that lie on what cooks, is a change of its own.

## What Changes

- **Two at one fire.** What cooks came before everybody as soon as anybody stood on the fire, so the flame, the sticks, the fish and the pot were painted on the head of a friend who stood in front. They are now one row past the feet of whoever stands on the fire: before that one, behind who stands in front of them both. A fire or a palm in front is before them again too.
- **The raft's lamp is on its own row.** It was sorted 13 px over its foot and lay on the back of whoever stood right in front of it. Every other fitting keeps its order, and all of them are in a test now.
- **One fish at every moment.** What was taken again while it still flew to the sticks went on to the bar, and a second one left the bar for the hands. It turns round in the air, on every screen, and so do the pot and what goes on the rack.
- **The papers say what is so.** In `que-se-vea-el-pescao`: the two rules that say that no low picture opens round people name the raft's box, the rack shows one piece for each thing on it, a bait goes into its nasa; its test of the box puts somebody behind it. In `y-la-balsa-otra-vez` (v2): the levels of the raft, its logs and whoever pushes it.

## Impact

- Specs: inventory-hud ("A fire underfoot is seen" modified), art-pass ("A raft ashore is underfoot", "What is won flies to the hands" modified). Put right in the delta of `que-se-vea-el-pescao`, which is not archived yet: art-pass ("What is put in goes out of the hands", "What lies behind a big picture shows", "Nobody is lost behind a building"), crafting-inventory ("Setting a stack down").
- Code: `FrontRow` (new), `StructureLook`, `PutFly`, `CoopSession.draw_take` and `draw_put`, `LaidLight`, `Raft.job_offset`.
- Drawing only: no rule, number, message or text changes. With one player offline the same.
