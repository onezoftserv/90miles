## Context

Four small faults, each between two pieces of work that were right by themselves. Nothing here changes a rule of the crossing or a yield.

## Decisions

- **D1 The tow reads the pictures.** Where the sea comes up to a raft, how long it is and where a boat ends are written beside each sheet (`DeckArt`), and everything else at sea already reads them there. The tow now does too, for the eight boats that tow, so the next raft or boat drawn at another size needs nothing here. The rope is the fisherman's (`CrossingFishermanLook`): one kind of tow line in the game.
- **D2 What lies is drawn lying.** The page and the plank are 16 px high, under the 24 px from which a picture has to open for what is behind it (`SeeThrough.LOW_PX`). Rejected: moving the clue off the cells round the mast. The buoy has too few cells, and moving it would deal the box again on every island. Rejected: a smaller post. A post stuck in a steel deck was wrong at any size.
- **D3 No answer in the picture.** The box's own lock shows a five and a four. The same tile on the clue would read as part of the answer, so the plank has three tiles with nothing on them, one a dial.
- **D4 The hotel's own numbers.** `PoiData.hides` is what the picture hides past the roof and behind it: 3 cells a side and 8 rows for a picture of 128 by 144 px. A house keeps the rule's own 1 and 4. Rejected: raising `rows_behind`, which the generator's placer reads: every hotel island would be dealt again, its finds too. Rejected: one bigger number for every roof, which would send people away from the porch of a small house.

- **D5 The picture says that it carries the words.** `DecorLook.carries_words` is on the drawing's side, with the texture. First tried: naming the thing in the sign's own `look`. That goes into the island's text, and the caches, the finds and the routes are rolled from its rows and its hash, so a change of picture dealt every run again (seen at once: the plants of the reef had moved). The sign keeps its own cell in the island, empty now, for the same reason; only its node stands at the thing. Rejected: moving the board to a free cell clear of the picture. A bus stop does not need a second board to say that it is a bus stop.
- **D6 The raft for sale keeps its board.** SE VENDE BALSA is a board somebody stuck in the sand, and so are the hut's note, the ford's and the blue hole's.

## Reference games

No mechanic is designed or changed here, so nothing is borrowed: the four things keep the rules of the changes that made them (`a-remolque`, `candado-de-domino`, `las-consignas`, `libreta-page`, `los-parajes`, `a-la-medida`), whose designs name their references.

## Risks

- A run saved on a hotel island and gone on with after this change stands its slogans on other cells. The order read so far is kept by slot, not by cell, so nothing read is lost.
