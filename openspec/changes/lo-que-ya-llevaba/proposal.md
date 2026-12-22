# lo-que-ya-llevaba: a dropped connection does not cost you the night

## Why

The whole-run co-op check had never been played over a bad connection. Two whole two-player runs over one (about 220 ms there and back with 2% of the packets lost; about 300 ms with 5% lost and 2% out of order) passed every check. Dropping a client at awkward moments (swimming, asleep, down, revived while away, carrying cargo, captive, reading, as the raft lands and just before) gave the body back as it was each time, but not everything written down about it. A player who rejoins has a new peer id, and a few of the host's books kept the old one:

- the seconds slept this night, so whoever dropped at 4 in the morning woke at dawn without the night's rest, and the day slept so far in the family's bed;
- the found texts read, so a letter read before the drop paid its Ánimo and its effects a second time, and its pages began again;
- the first hearing of El Loco's radio, paid again; the inspector's calm after an inspection; the rock that had already cut a swimmer;
- the crossing that ended for them while the party waited on others: who sailed with them was read as having had no crossing, and they washed up as if they had come by no raft.

## What Changes

- What a player did before their connection dropped is still theirs after they come back, in each of those.
- The whole-run check can be played over a bad line (`COOP_LINK`), and the by-hand comparison drops the client at a chosen moment (`MOMENT`) and lists whatever still names a returned player's old peer id.

## Impact

- Specs: coop-networking.
- Code: `PeerBook` (new, two small functions), `RestKeeper`, `Lectura`, `RadioSet`, `InspectorKeeper`, `Crossing`, `IslandTravel`; `tools/net/coop_full_run.sh`, `tests/manual/coop_mirror_probe.gd`.
- Solo: the lone player never drops, so nothing changes.
