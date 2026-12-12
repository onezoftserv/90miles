## 1. Fix

- [x] The locker's unload for a launch sends nothing (`test_escape_routes_net.gd`, the client frees its raft on the departure; fails without the fix)
- [x] `CoopSession.run_peers`; raft, locker, stove and synced build sites send to it
- [x] Test: a joiner without the raft yet gets no raft message (`test_el_cajon_net.gd`; fails without the fix)

## 2. Run script

- [x] The dolphins step waits out a squall; a refused start says why and asks once more
- [x] A differing view is taken again after 2 s; only a lasting difference fails

## 3. Checks

- [x] Smoke and the network GUT files touching rafts, sites and joins
- [x] CI `coop` job green
