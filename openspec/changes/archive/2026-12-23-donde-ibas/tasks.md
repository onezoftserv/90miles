## 1. The message

- [x] 1.1 `IntentRuns`: written and read back the same, small for a straight walk, strict with what is not ours; tests.
- [x] 1.2 `PlayerNet` sends every unacknowledged run, whole after a quiet host and nothing shorter meanwhile; tests.
- [x] 1.3 The host's limits and its queue hold all a client keeps, and a client makes no step it could not keep; tests.

## 2. Checks

- [x] 2.1 A cut of 1, 2 and 3 s between a host and a client: nobody is thrown; one with exactly one player offline.
- [x] 2.2 Two copies over four lines before and after (`tools/net/bad_line.py --acts cuts,stalls`).
- [x] 2.3 A second reading by somebody who did not write it: a cut of only the way there, steps from before a landing, a press while standing still, the notice, and repeats that cost the host; tests that fail without each.
- [x] 2.4 Import, the related tests, smoke, `openspec validate donde-ibas`; the full suite in CI.
- [x] 2.5 A way there that is dead for longer than 10 s throws nobody back; a test.
