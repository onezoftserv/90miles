# Proposal: mareas

## Why

`weather-daynight` has had a "Tides" requirement since the first spec, and the design docs lean on it (reef flats "low tide only", the Pescador "reads the tide"), but no code ever set a tide: the DST study's repo check says so in one line, "Tides do not run", and two of its ideas wait on it (the *Tide mark* on the clock row and the *Cueva de bajamar*). An island today is the same at noon and at midnight except for the light. A tide gives the shoreline a clock the player can read and plan around, and gives the reef's cave a reason to be visited at a chosen hour.

## What Changes

- **Tides run.** The tide is a pure reading of the one day clock (`Tide.is_low`): four turns a day by data (`tide_tuning.tres`), so a day has two lows and two highs, the same every day. The host owns the clock and every client's follows it (the same resync as the phase and the weather), so every peer turns the tide at the same time of day and nothing new is sent for it.
- **The tide band.** After an island is built, its band is worked out from the terrain alone: the shallows within `band_tiles` (1) of a beach cell that nothing stands on. At low tide those cells are dry sand for the players (full walking speed, no wading) and for the creatures' grids; at high tide they are shallows again, and a player standing there is simply wading. The island generator is not touched and the built layout is never changed: players read a live copy of the ground.
- **The low-tide chamber.** A reef whose limestone cave was placed (islands 4 to 6 of the journey) gets an inner chamber: up to 3 joined rock cells 2 to 4 tiles from the cave's shade, picked from the island's seed. At low tide it is dry floor with a crevice that holds a cache (two rolls of rarer finds: fins, a lure, a flare, cans, a compass, a conch); at high tide it is deep water and the crevice cannot be searched. A player still inside when it floods pays for it: 12 energy and 8 morale at once, a 50% chance the water takes one unit of what is in their hand (left floating in the chamber), and the way out is a swim. The water is shown coming back in three steps over the last 45 s.
- **The tide mark.** On the rocks beside the chamber stands a notched stone with the waterline on it, with a red tick per warning step as the turn comes. On the HUD, in the gap left of the clock window, a small mark shows the water low or high, an arrow for the way it turns next and three pips that go out as the turn comes (orange inside the warning time).
- **Creatures follow.** On the host the island's `AStarGrid2D` grids take every tide change (`CreatureNav.set_tide_cell`), and a creature the turn leaves on a cell it cannot use (a crab in the flooded chamber, a fish on the uncovered sand) is put on the nearest cell it can use and plans again.

## Solo

Everything here is one player's: the tide turns by the clock with no second peer, the lone player walks the uncovered sand, searches the cache with a 4 s hold and swims out alone if caught. Nothing needs a teammate. `test_mareas.gd` runs every case with exactly 1 player, offline; `test_mareas_net.gd` runs the host-and-client cases.

## Numbers (provisional, all in `game/resources/tide_tuning.tres`)

| What | Value |
| --- | --- |
| Turns (seconds since dawn) | 90, 270, 450, 630: low 09:00 to 15:00 and 21:00 to 03:00 |
| Warning | 45 s in 3 steps |
| Band | 1 tile of shallows from the beach |
| Chamber | 3 cells, 2 to 4 tiles from the cave's shade |
| Cache | 4 s hold, 2 rolls of 6 rows |
| Caught | energy -12, morale -8, 50% to lose 1 unit from the hand |

## Not in this change

Tide pools that fill and empty, the man o' war stranding, mangrove paths, beached boats floating, king tides, the moon. `weather-daynight` "Tides" keeps those as later work.
