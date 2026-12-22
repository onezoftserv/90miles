## Context

`--speed` existed and set only `Engine.time_scale`, which makes each physics step longer: at 2 the game would simulate steps of 1/30 s, a different game from the one players have, and the host would refuse half of what its clients send, because its rate limits read the real clock.

## Decisions

- **Same steps, more of them.** `physics_ticks_per_second` goes up with `time_scale`, so a step is 1/60 of a game second at any speed. Movement, hits, drains and holds are computed exactly as before.
- **The host's limits read game time.** The session's and the shell's clocks can be set from outside; the run sets both to the real clock times the speed. A client still may send at most what the limits allow for the game time that passed, so the limits stay under test.
- **The network keeps real time.** A packet takes as long as before, so at double speed the clients' views are twice as old in game time. That makes the comparisons harder to pass, never easier.
- **Frames are capped at 60 a game second.** Two islands with four players took 700 s of processor time without the cap and 289 s with it, in the same 184 s.
- **Speed 2, not more.** At 2 the four programs use a little over half of the runner's cores. Runners differ about 2.5 times in speed, and a run whose machine cannot keep up would only fall back towards real time, since no limit ends before its game time was simulated.
- **Rejected: splitting the run in two jobs, or shorter seas.** Either would stop checking one whole run from the lobby to the summary.

- **A time limit holds in both clocks.** At double speed 60 game seconds are 30 real ones, and the network takes 15 to 30 real seconds to notice a killed client, so the first whole run failed there. Some waits are for game time (a boat, a clear sky) and some for real time (the network, a program starting, an island being made). Waiting for both keeps every limit at least as long as it was; a run that passes never reaches one.

## References

None borrowed: this is our own test script.
