## Why

Sixteen runs played for the second look at what a player sees between runs (2026-12-22) showed three ends that said too little:

- **The promise vanishes.** Every run opens on somebody left on the shore, the best hook the game has. On a landing the summary answers it. On a loss it is never mentioned again: the four runs that ended in a death ended on a page that had forgotten the daughter, the grandfather's pills, the neighbor's photo and the roof.
- **"Devuelto" teaches nothing.** Being taken home from the last crossing, minutes from land, is the hardest loss there is, and the only one that can be avoided whose row gives no advice. Thirst gets a tip; this got twenty-seven coconuts.
- **An arrest leaves no trace.** One run was caught twice and started over twice: forty-seven minutes, two islands and one line in the libreta.

## What Changes

- Whoever dies reads first in their libreta how things stand on the shore with what they promised: eighteen lines, one a promise, under "Pendiente". They laugh at the thing promised (the horse nobody promised, the watch stopped in ninety-six), never at the wait or the death.
- Whoever is taken home from the last crossing gets a tip on their row, like any death: two, in turn.
- Each time the guard catches the party and lets it go, the libreta says so, in other words each time.

## Impact

- Specs: `libreta` (two new requirements), `endings-progression` (one).
- Code: `Libreta.promise_owed`, `LibretaKeeper.close_run` and `_on_let_go`, `RunSummary.speak_anew`; the states `promise_owed` and `captured` in `libreta_lines.tres`, `devuelto` in `death_tips.tres`.
- Nothing is sent to another peer, nothing in the simulation reads it, and there is no new field in the profile.
