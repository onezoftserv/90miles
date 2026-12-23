## Why

Eight runs in a row on one profile (2026-12-22) ended on eight summaries whose libreta told almost the same trip. The raft arrives worn and somebody lands at night in nearly every run, and each of those had two lines: runs 1, 3, 5 and 7 read one of them and runs 2, 4, 6 and 8 the other. The stops' own lines speak of any island, so a first night by the blue hole and a first night on the coast cay read alike. The libreta is what a run leaves behind to read, and the last page of it waits on the sandbar for the next one.

## What Changes

- Every cay a run can write about, each variant apart, has two or three lines of its own (35 in all). The first time this player reaches it, the libreta writes one of them, before the worn raft and the night; what is left to say of it comes on a later visit.
- The worn raft and the night, two lines each when this was measured and five since `otra-vez-en-la-libreta`, go to eight.
- The page the next run finds on the sandbar says the sea sent it back, because its line now speaks of another cay; and a run left for later keeps the line its island had.

## Impact

- Specs: `libreta` "A line per island", "Lines that answer the run", "Runs talk to each other".
- Code: `libreta.gd` (which line), `libreta_keeper.gd` (which cay), `run_save_keeper.gd` (the line is kept with the arrival); 43 lines in `libreta_lines.tres`. A new cay's lines are a content edit.
- Nothing is sent to another peer, and nothing in the simulation reads it.
