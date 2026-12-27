## Context

The ground that the rules read turns at once (`TideKeeper.live`). The picture follows with an edge that runs over the sand (`TideCreep`): six seconds before a turn that the clock foresees, three seconds after one that nobody foresees, the surge. The host took the pick-ups in the frame of the turn, so with the surge they went before the water came and with the king tide after it. On the way down `StormFinds` already waits for the edge.

## Reference games

- **DCSS** (`source/dgn-shoals.cc`: `_shoals_apply_tide`, `_shoals_apply_tide_at`, `_shoals_tide_wash_blood_away_at`): the tide of the Shoals floods cell by cell from the water's side and washes the blood off each cell it covers. Borrowed: a mark on the ground goes as the water passes it. Its items lie on under the water; rejected, since here the sea takes them by rule.
- **Brogue CE** (`src/brogue/Items.c`: `updateFloorItems`, terrain with `T_MOVES_ITEMS`): what lies in deep water drifts to a cell beside it, in sight. Borrowed: that water takes a thing where one can see it. Rejected: the drifting, which would be a new rule with a place to end.
- **Shattered Pixel Dungeon** has no tide, and what lies on its water lies there for good.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, the rocks at sea and "Falling overboard"): some of what falls into the sea sinks and some of it floats. Borrowed: both, what is loose goes down and what floats stays where it was. It has no tide on its islands.

## Decisions

- **D1. The host takes later, each screen draws its own.** What a rise takes is settled at the turn, as before, on every peer from the same ground (`TideKeeper.is_taking`). The host frees it four seconds later (`TAKES_AFTER_S`: the edge's three, and one for the going under), by the clock of the storm or the day, so a clock that jumps leaves nothing half taken, and a surge that falls takes at once what it still owed. Between the two each peer draws by its own edge (`TideTakes`, `TerrainView.is_sea_over`). Rejected: the host telling when, since two screens' edges are not on the same pixel in the same frame; and waiting for the edge on the host only, since the host may be looking at another part of the island.
- **D2. It can be picked up until it is under.** What is seen can be taken, what is not seen cannot (`WorldItem.under_sea`, as with `StormFinds`; it is a word of the thing itself and not of its drawing, so a run with its art stripped plays the same). It is at most four seconds more than before for one who stands there with the water coming. Rejected: things that are seen and refuse to be picked up.
- **D3. What a guest must not lose.** A guest marks the same things and keeps the marks four seconds more (`WORD_S`), in case the host's word is late. If the host has not taken a thing by then, it is seen again. One who hears of a rise more than four seconds late marks nothing.
- **D4. The king tide is taken from its edge on.** Its edge sets out six seconds before midday, so from then on what lies on its ground is being taken (`_king_near`). The host's turn is still at midday, and a thing set down before it goes too.
- **D5. Three steps, by cutting.** The icon goes down by quarters of its height with what is under the line cut off, foot on the line, whole pixels. No fade: a thing half seen through water would be a second way of drawing water. `TideCreep.LIES_PX` lets the edge pass the thing's foot and not only the middle of its cell, or the first step was cut off over dry sand.
- **D6. The burnt spot asks the same question.** `TideTakes.is_over(point)`, in any water that comes in over it. It goes by the steps in which it wears away, only faster.
- **D7. A lamp goes out with its first step down.** What burns on a thing is not part of its icon: the flame is a child of the pick-up, the pool is one of its light, and the clear place is the night's (`NightDarkness`). All three ask the light (`LightSpot.drowned`), which asks the thing (`WorldItem.in_sea`), so what `StormFinds` still keeps under the sea has no light either. The water has the foot of the lamp then; rejected: a flame that goes down with the icon and burns on in the water. The light stays in its group until the host takes the lamp, since what it holds back and whom it shows are the host's rules and two screens' edges differ. The frames between the lamp's going and the light's say what the last one said, or it would shine once more.

## Not changed

- The save. It counts what the player set down and is still lying about (`RunSaveKeeper`). A run left in those four seconds still has it, as one left a moment before the rise; the next save after them does not.
- The everyday tide takes nothing from its band, nor the final bar's flood from its rings.
- A lit fire on a flooded ring still goes out as the ground turns, up to three seconds before the edge is there.
