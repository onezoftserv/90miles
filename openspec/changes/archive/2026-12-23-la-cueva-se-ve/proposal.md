# la-cueva-se-ve

## Why

Every reef from island 4 on has a limestone cave. It is the cay's only shade, two cups of fresh water a day, a place to rest, and beside it the hollow that the tide opens, with one of the best finds of the journey. The game speaks of it: "Bajó la marea y se secó el fondo de la cueva. Hay una grieta en la piedra."

There was no cave to see. The whole-run hunt of 2026-12-23 stood on the spot: bare rock with a soft shadow on it and a glass of water. Every other shaded place has its picture (the hut, the watch post, the houses, the hotel, the radio cave); the reef's cave was never given one. The hollow could not be found either: on the run that was looked at, a sea grape tree grew over it.

## What changes

- The cave is drawn: a wide low mouth in a heap of dogtooth rock, stone teeth, two bats asleep, the drip, and a floor of damp stone, three tiles by three, with the hollow where the water gathers. It stands over the cave's shade and nowhere else.
- The tide's hollow and its mark are never dealt behind the cave's rock while there is other room.
- No plant grows over the hollow or the mark, and no crown hangs over them.

## Impact

- `tools/art/monte.py` (`cueva_caliza`, `suelo_cueva`), the two pictures, `game/scenes/art/cueva_caliza.tscn`, `shelter_art.tres`
- `game/scripts/world/tide_band.gd` (`cave_roof`, `behind_cave`, `chamber`, `mark_cell`), `tide_keeper.gd` (`laid_on`), `game/scenes/art/growth_view.gd`
- The islands dealt are the same, cell by cell. The hollow lies on another cell on some reefs and rocky keys: it is worked out from the island on every peer, so nothing new is sent.
