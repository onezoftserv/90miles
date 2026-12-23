## Decisions

- **D1. The bag follows the cajón.** A bundle listed in an arrival bag and no longer about was opened, so its kind's leavings (`JabaTuning.leaves_item_id`) are given back if one is still about, out of the same count as everything else. A cloth used up since stays gone and nothing comes twice.
- **D2. In a party they come out of what is left after the shares.** A player's share holds only what their bag listed, which never names the leavings. `RunSave._still_there` therefore takes where the leavings come out of (`spare`): the run's own count, never the share. A listed cloth keeps its place first.

## References

This only restores a rule already decided, so nothing new is borrowed from the reference games.
