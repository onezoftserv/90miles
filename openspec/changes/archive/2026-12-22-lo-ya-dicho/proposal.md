# lo-ya-dicho: nobody is told the same thing twice at sea

## Why

The co-op pass of 2026-12-22 compared a crossing on the host, a client, a late joiner and a rider who dropped and came back, property by property, leaving three islands (the sandbar, a reef, the last bar) with one of everything adrift. The crossing matched but for one thing: the bottle and the encounters (the castaway, the turtle, the other raft) were sent without the time they were settled. A rider who came back took them for new: "¡Una botella con un papel adentro!" and "¡Súbelo, súbelo!" showed again, and whoever had fished the bottle out had its note open over the screen again in the middle of the crossing.

## What Changes

- The bottle and the encounters travel with the crossing time they were settled at, as the bale already does.
- The note opens only while the find is fresh (the line's seconds).
- The by-hand comparison (`tests/manual/coop_mirror_probe.gd`) gains the crossing (`SEA=1`).

## Impact

- Specs: crossing.
- Code: `CrossingBottle`, `CrossingEncounter`, `Crossing.play_state`.
- Solo: nothing is sent and nothing changes.
