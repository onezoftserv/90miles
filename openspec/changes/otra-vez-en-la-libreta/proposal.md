## Why

Since `te-conozco` people know a face from earlier runs, and the player's notebook did not. On a tenth run Ramón said "you again" and the libreta wrote "an old man minds lobster traps here", as if they had just met. The same notebook opens every run on one of eight promises and writes one of four lines at each stop, so after four runs each of its pages was one already read. And a feat, the thing a returning player does most, had one sentence.

## What Changes

- After the first talk of a run with somebody met in an earlier one, the libreta writes about an old acquaintance: three lines for each of the 16 people it writes about, one it has not written yet.
- The promise that opens a run comes from 16, not eight, each with the line that answers it on landing.
- Eight lines for each stop, not four; five for a night arrival and for a worn raft, not two; six for a friend lost on the way, not three; eight for the landing, not four.
- Three ways for each of the seven feats, a new one each time.
- 111 lines in Spanish and English, in the tone of `reirse-de-to`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `libreta`: "The promise", "A line per island" and "Feats in the libreta".
- `npcs-dialogue`: "The NPC in the libreta".

## Impact

16 `*_libreta.tres`, `libreta_lines.tres`, `feat_lines.tres`; `libreta_keeper.gd`, `npc_keeper.gd`, `feat_lines.gd`, `coop_session.gd` (who picks a feat's words: each peer's notebook, not the session). Nothing is sent that was not sent before, and nothing in the simulation reads the libreta.
