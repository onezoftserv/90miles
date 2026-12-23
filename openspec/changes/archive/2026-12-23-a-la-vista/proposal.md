## Why

The owner asked for a full pass over the art, "looking at each thing by itself". A last look at the game with everybody's work of the day joined found four places where one drawing spoils another:

- **The raft in tow is cut in half.** `a-remolque` was written against the old raft, and went in just after `la-balsa-de-verdad` drew it at a person's size. The sea still came up to the old picture's row, so all but the raft's front was under water, and its rope hung from under the boat, not from its stern.
- **A signpost that is no signpost.** The clue to the padlocked box says "scratched on a plank", and two notes say "a page under a stone". All three were the same board on a post, as tall as a person's chest. On the weather buoy, five steps across, it stood before the mast and covered the 68 painted on it, which is the thing to read there.
- **A signpost before the thing it speaks of.** Eleven places of the islands say their words are on the thing itself: the boat's name on her bow, the paper on the refrigerator's door, the bus stop's board, the scarecrow's cardboard. The big pictures of the art pass show them there. The old board on a post still stood one step away: inside the boat, before the television, through the bicycle raft.
- **Slogans behind the hotel.** The rule that keeps people and signs off the ground a building hides counts a house. The hotel is twice as tall and half as wide again, so a slogan's wall could stand behind it and show through under the hotel's own sign.

## What Changes

- **The raft comes whole**, a rope's length behind the stern of whichever boat tows it, tied at its two front corners with the same line the Miami fisherman uses.
- **A page under a stone and a scratched plank** get pictures of their own. They lie on the ground and hide nothing. The plank's tiles are rubbed out: the numbers are in what it says.
- **What is written on a thing is read from it.** Those eleven draw no board, and "Mirar" shows at the thing's foot. The antenna has its paper in a nylon bag on the pole now, and the dead light its riveted plate.
- **The hotel says how much ground it hides**, and nobody stands and no box or sign is put there.

## Impact

- Specs: `art-pass`, `crossing`, `island-generation`.
- Code: `crossing_tow_look.gd`, `npc_placement.gd`, `PoiData.hides`, one line each in `domino_keeper.gd`, `consigna_keeper.gd` and `libreta_keeper.gd`, `DecorLook.carries_words`, `DecorArtData.words_on`, `IslandSign.write_on_thing`; tools `trastos.py` and `monte.py`; two new pictures and two mended.
- On the storm key's hotel alone the slogans, and the people whose place was behind it, may stand on other cells than before for the same seed. A sign written on a thing is read from the thing's foot, one or two steps from where its post stood; the post's cell stays empty. Everything else is drawing only: the text an island is dealt from, its hash and its rows do not change.
