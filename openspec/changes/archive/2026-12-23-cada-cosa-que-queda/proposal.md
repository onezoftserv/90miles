## Why

The owner asked for the whole art to be looked at again, "looking at each thing by itself". An item is seen twice, tiny on the sand and tiny in the bag, and many of the old icons needed their name: the board read as a thermometer, the net as a pinecone, the nails as a sheet of zinc, the resin as a leaf. A glass of rain was a blue rectangle and a glass of sea a dark one. At the end of a run, the empty chairs came up to a person's knee and the public phone to their waist.

This change takes the second half of the icons by name, `life_vest` to `wreck_motor`, the two officers' portraits, and the things the endings' pictures are made of. The first half of the icons is `cada-cosa-de-la-bolsa`.

## What Changes

- **77 item icons drawn again**, out of 85. Families look like families: the glasses of water are one glass, the pot's dishes one enamel bowl, the net and the tangled net one net, the two baseballs, the sea grapes ripe and green, the coolers, the drums. Eight that were clear already stay as they were.
- **The two portraits**, Captain Rodríguez and Lieutenant Delgado, drawn again with light from the top left, a face that turns, and an expression.
- **The endings' things at people's size**: a plastic chair as high as a shoulder, a public phone that whoever calls can reach, a pier of worn planks and roped posts, a cutter's deck of steel and tread plate that runs off both sides of the picture, and the six things left on the chairs.
- **A painter for all of it**, `tools/art/things.py`, with no pack. The rain cup was the last icon cut straight from a pack.
- The chairs of two endings are set a little further apart, so nobody's is hidden, and the phone stands 4 px nearer its caller.
- **A cross on a medicine is green**: the pills, the prescription and the suero.

## Impact

- Specs: `art-pass`.
- Tools: `things.py` and its test; `item_icons.json`, `structure_sheets.json`.
- Data: `ending_los_que_llegamos.tres`, `ending_se_quedaron.tres`: where the chairs stand; `ending_solo.tres`: where the phone does.
- Looks only: no item, weight, reach or rule changes. Solo and co-op see the same pictures.
