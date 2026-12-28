## Why

The rising sea (`la-mar-llega-primero`) and the hurricane (`despues-del-ciclon`) were read once more against the game after they went in (2026-12-27). Five things did not do what the rules promise, and some sentences said what is not so.

## What Changes

- **The sea takes a thing at the drawn edge, wherever in its cell it lies.** The edge is a line of pixels, and the game asked it about the middle of the cell. A lamp set down with one's feet almost in the water burnt on the open sea for nearly two seconds, and a thing at the landward side was cut off on dry sand.
- **What is on its way down is seen whole.** A thing let go of where the edge had just passed was cut off in the air.
- **Nobody lifts what the sea covers.** A crab took a rope out of the water after it had gone under, and the nudge of the dead moved it there.
- **Who comes in as a ring goes under** no longer sees things go that lie in the shallows of the rings before it, and come back seconds later.
- **The wind walks nobody, however long a computer stops.** From about half a second on, the friends that the hurricane was carrying still turned down the wind and took a step.
- **The sentences.** The king tide comes at 15:00 and goes at 03:00, a guest can take a thing from under the sea until the host does, a friend who walks as a crab sees the beach's finds come out from under the sea, and what a storm takes goes into water near it in one to two seconds. They are put right in the changes that say them, which are not archived yet.

## Impact

- Specs: art-pass ("The sea takes what it reaches", "The wind is not a walk" modified), weather-daynight ("What the storm leaves is uncovered" modified).
- It goes to the archive last of four: `lo-que-el-ciclon-se-lleva`, then `la-mar-llega-primero` and `despues-del-ciclon`, then this one. Each of these three requirements starts from the text that those leave.
- Code: `TideCreep`, `TerrainView.is_sea_over`, `TideTakes`, `StormFinds`, `TideKeeper`, `Anima.loose_item_near`, `NetMotion`, `PlayerNet.gone_s`, `WindStance`. One rule changes, on the host: what the dead can lift and nudge. No message, no text, no sound, nothing in the save. With one player offline the same.
