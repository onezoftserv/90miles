# Tasks: obra-vieja

- [x] 1 `BuildSite.holds_state()`: true on the host, in solo and for an unsynced site; on a synced client once the host's first state has come
- [x] 2 `WorkFx._read_sites` skips a site that does not hold the host's state yet
- [x] 3 Host-and-joiner test over ENet: a view bound before the site's state arrives lands no tick for the old progress, and new work still lands (`test_work_wobble_net.gd`, turned on from pending)
- [x] 4 The solo and net suites near build sites and work ticks pass unchanged
