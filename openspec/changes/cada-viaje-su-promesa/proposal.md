## Why

The first thing a new run says is the promise: who you left on the shore and what you told them. It is the sentence that says "this is another trip". There were eight when this was measured, picked by the run's seed and nothing else, so within eight runs six players out of ten opened twice in a row on the same one. `otra-vez-en-la-libreta` made them sixteen, still by the seed alone. Everything else the libreta writes already passes over what was read (`te-conozco`); the opening line, the one everybody reads, was left out.

## What Changes

- A new run opens on a promise this player has not read in a finished run, and once all were told, on the one told longest ago. The landing's answer follows it.
- Two more people to leave on the shore: eighteen promises and their eighteen answers.

## Impact

- Specs: `libreta` "The promise", "A line per island" (only its sentence about the promise).
- Code: `Libreta.promise` and `promise_kept`, `LibretaKeeper.close_run`; four lines in `libreta_lines.tres`.
- Nothing is sent to another peer, nothing in the simulation reads it, and there is no new field in the profile.
