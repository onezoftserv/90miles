# Design: suelta-a-tiempo

## Context

`Raft` (a built raft) launches the route of whoever holds interact on it for `Raft.LAUNCH_HOLD_S` (1 s). A `BuildSite` completes by putting the raft structure in its own place, so the builders stand on the raft the moment it exists. A press only picks a target when it is fresh (`player.gd`), so a hold that runs through the completion never launches; but the co-op script's `_press_until` lets go for 0.2 s every 2.5 s and presses again without looking, and a client decides whether to press again from its own view, which trails the host by the network and its own frame (1.3 to 2.5 s frames on islands 5 and 6 in the failing run). A fresh client press that reaches the host after completion, held 2.5 s, launches the raft with everyone near.

Evidence from the failing run (job 150741022945): host crossing notes `Crossing3` (crossing 4) then `Crossing5` (crossing 5); a host frame note "(island 6, flow 3)" between "island 5: everyone at the raft site" and "island 5: the party built the raft"; that check's "site progress 1.00" is the fallback for a freed site; client 1 at (5300, -3920), which is deck spot 0 of crossing 5 (origin 5 x 1024, -4096; deck centre +192, +176; spots 8 px apart), and island 6 for seed 1 spans cells 0 to 127 (landing at 184, 1032 px).

## Decisions

- **Shorter presses, not a check of the prompt.** The host steps a client's intents with their own time steps, so a hold on the host never lasts longer than the client's physics time, which never runs ahead of wall time (a stalled frame steps at most 8 ticks). A press of half the launch hold therefore can never launch, at any lag. Work on a site accumulates per tick while held, so short presses build at about 70% duty, well inside the 200 s budget.
- **Only the raft hold changes.** Fitting holds stand at the raft's work point and the stove at its own spot, each nearer than the raft; Vieja's 8 s hold keeps its long press.
- **A guard that names the cause.** `Crossing.next_serial` counts crossings started; the build checks it and the island index did not move, so a recurrence fails on the island where it happens, with that reason, not two islands later.
- **At sea is not ashore.** `session.has_left(peer)` is true from a launch until the next island's routes replace the old ones, so the script's island waits now wait for the landing.
- **Calm at each landing.** `WeatherCycle.start_weather(calm)` and `send_sky` when a squall (or a warned one) is up as an island starts; with rolls off nothing else brings one on land. The squall a crossing starts is the crossing's beat, which the script still plays at sea.
- **Flat through the cutter.** The crossings after the first two play their rolled sea, which comes from an unseeded generator, so the final crossing's last pass differs from run to run (20 beats in the failing CI run, 23 in the local replay). A rider aboard, untied and out of the water shows to the beam, which spots the raft in 0.6 s, and the chase ends in a ram unless the raft reaches the dark side. Every physics frame from the launch until the pass ends (passed, lost or caught), the host ties every rider aboard (`Crossing.tie`, the play a careful party has); a tied rider also stays aboard through the Strait's squall. Then it unties them. Removing the cutter's beat was rejected: its beam and loudhailer still reach every client this way.
- **Left to coop-run-steady.** The locker's message after a launch (the late joiner's "Node not found ... Session/Raft") and a retake of differing views came in with coop-run-steady (#191); this change found the same two and dropped its own copies when that merged.
- **The game keeps its 1 s launch.** A grace after building (rejected): a person sees the prompt change to the raft during the hold and lets go; the launch hold already is the confirmation.

## Reference games

No game mechanic changes, so nothing is borrowed or rejected from Shattered Pixel Dungeon, Brogue CE, DCSS or Don't Starve Together.

## Risks

- The build takes a little longer in the check (shorter presses); its 200 s budget has room.
