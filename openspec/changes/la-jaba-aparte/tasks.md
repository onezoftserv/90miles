## 1. The bag apart

- [x] 1.1 `BagSync` with the bag alone, paced by `SyncPace`; tests over a real connection: seldom while it rests, at once when it changes, whole for who joins, and exactly one player offline.

- [x] 1.2 The version stamp has each value of a player that is sent, in order, and the form of a client's steps; tests.

## 2. Checks

- [x] 2.1 What the host sends before and after, with two copies and with four on a full island (`tools/net/bad_line.py`).
- [x] 2.2 Import, the related tests, smoke, `openspec validate la-jaba-aparte`; the full suite in CI.
