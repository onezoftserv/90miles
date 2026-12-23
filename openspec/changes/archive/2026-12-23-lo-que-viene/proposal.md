## Why

Four things on the HUD say that something is coming, and in the owner's full pass over the art (2026-12-22) they turned out to be the ones nobody had drawn: rectangles put there by code.

- At sea, the strip was a blue bar with a yellow tick, the same shape as a meter. What it measures, how far the raft is between two islands, had to be guessed.
- The tide was a blue block 7 px wide beside the clock, with a crumb of sand under it.
- The patrol boat on the horizon was 9×7: two boxes, pushed into the screen's corner. It could also stand on top of the tide, and with the tide beside the clock there was a stretch of the band where it went back and forth between two windows.
- The squall was a grey bar across the top, 6 px, behind the windows.

## What Changes

- **The crossing's strip is the crossing in small**: the cay left behind, dim; the cay ahead, green, or Florida's lit coast over the Strait; and, on the water between them, what the party rides, one picture for each vessel, with its wake. A swimmer is a swimmer. The water behind is lighter.
- **The tide has a window of its own** with a painted post on the shore. The water stands at its foot or up it, in six heights, so each step of the last tide is seen. The arrow and the three pips are larger.
- **The patrol boat is a boat**, 17×10, in a small window with its pips, its bow to the view's middle. It keeps a pixel from the screen's edge and from every window, the tide's too, and windows with no room between them count as one.
- **The squall comes as clouds**, a bank of them along the top, with the rain already under it.
- The tide is not shown to a player at sea: its island is behind.

## Impact

- Specs: `ui-shell`, `guardacostas-stealth`.
- Code: `CrossingHud`, `TideMark`, `PatrolHorizon`, `HorizonLine`, `AparecidosView` (the false boat stands where a true one would).
- Art: `crossing_marks`, `tide_mark`, `boat_chip_*` and `squall_bank`, drawn by the new `tools/art/horizon.py`; the three boat chips leave `ui_kit.json`.
- No rule, number, time, text or message changes.
