## Why

In the filmed hurricane (2026-12-27) the things lying on a strip of sand were gone in the frame in which the ground turned, two to three seconds before the drawn sea got to them: they vanished from dry sand. What the storm uncovers waits for the water since `lo-que-el-ciclon-se-lleva`; the way up had no such care. In the same film the burnt spot of a bolt stayed drawn on the open sea after the surge had covered it.

## What Changes

- **The sea takes a thing when it gets there.** What lies on a strip that the surge takes stays there, and can still be picked up, until the drawn edge of the water is over it. Then it goes under in three steps, and is gone.
- **A lamp goes out as the water gets to it.** A chismosa or a torch that burns on that sand loses its flame, its pool and its place in the night with its first step down, and not a second later on the open sea.
- **The king tide the same.** It had the fault the other way round: its edge comes before the turn at 15:00, so things lay on the open sea and were all gone at once at the turn. Each goes under now as the edge gets to it.
- **A pool's catch goes down in its pool** when the high tide takes it back, instead of being gone in one frame.
- **A burnt spot is washed off.** The sea that runs over it puts its embers out and takes it in three steps.

## Impact

- Specs: art-pass ("The sea takes what it reaches" new, "Lightning on screen" modified), weather-daynight ("Hurricane boss", "The king tide", "Tide pools follow the tide" modified). The text of "Hurricane boss" starts from `lo-que-el-ciclon-se-lleva`, which goes to the archive first: filed after this one, its older text would take the four seconds out of the rule again.
- Code: `TideTakes` (new, one on every island and peer), `TideKeeper`, `Tide`, `HurricaneTuning`, `TideCreep`, `TerrainView`, `WorldItemLook`, `WorldItem` and `StormFinds` (`under_sea`), `ScorchMarks`, `LightningView`, `SandbarIsland`; `LightSpot`, `LaidLight` and `NightDarkness` for the lamps.
- One rule moves by four seconds: the host takes the things that much after the ground turned, so whoever is beside them has until the water is there. What the sea takes, what floats and what is set down in the water are as before. No new message. With one player offline the same.
