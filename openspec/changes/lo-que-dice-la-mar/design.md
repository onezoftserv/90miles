# Design: lo-que-dice-la-mar

## Decisions

**D1. A tow cuts, always.** A floor of 60 s asks for a crossing of 150 s to lose 60 %, and none is longer than 120 s. The floor is 20 s, the time a crossing needs for its calm start, one beat and the reef line, and a share that would pass it takes what there is. Losing the worst beat stays only for a crossing with nothing left to cut. The test cuts what the game rolls (every route, every island each tow is sold on, 25 seeds), not a plan made for it: the old tests passed on a 200 s crossing that never comes.

**D2. No beat before its warning.** A cut moves later beats toward the start. One that would come sooner than a danger's own lead (5 s; a swell's is 6) is dropped: a hit nobody could be told of is not a shorter crossing, it is a worse one. The reef line stays whatever the squall does, because the crossing's end is told by it.

**D2b. The sky's time is nobody's to move.** The tow left a squall at its own second, but two passes after it did not know tows that reach this far. The Strait moved whatever came after the reef line 30 s on, and in a towed crossing that is the squall: warned for 70 s, it hit at 100. It now moves the reef line and leaves the squall. The cutter's pass blamed any squall in the plan when it found no window; after a tow the crossing is often too short for the cutter with or without one, and the squall lies after the land. It now blames it only where the window would have fit. And since a towed last crossing often ends before any squall can be warned, the Strait's opening promises it only to whoever dawdles.

**D3. One place chooses the words.** `CrossingCalls` reads where the reader is (deck, board, overboard, adrift) and whether the route's own data lets a squall throw riders in, and hands the row the pair of lines. No route is named. A new vessel gets the right words from its data. The numbers and the times of the calls do not change; who is told what does.

**D4. "Al piso" goes.** `CrossingCutter` finds a rider who is untied and out of the water. Lying down is nothing in the game, so no line may order it. "Amárrate" is what works, on a deck that has a rope.

**D5. The Stream asks the crew.** The route's conditions are data; their scope is now any player, and the host narrows "any" to those the launch takes. Rejected: asking every player on the island, since papers on the beach steer nothing. The hold of the course was already the crew's (`CrossingDrift.mode_of`), so the launch now agrees with the sea. A crew that has the three between them always launches into the Stream, as a lone navigator did.

**D6. The wind is said where it opens a way.** The sail pulls the same in any weather; only the tarp sail route needs the trade wind. So the line asks the island's offered routes, by their data.

**D7. The light eases the current that is there.** The Strait's or the route's own. The other way, hiding the page on the Stream, would have made the favour of Caridad's lamp worth nothing on the route that needs it most.

**D8. What does not fit floats.** One seam: the bag's own `overflowed` signal, which on land lays a pick-up. At sea the player asks the crossing, by name, and `CrossingOverboard` floats it by the rules of what slips a hand. No new state is sent. Rejected: refusing the gift, since the castaway is helped whether or not there is a pocket.

**D9. The lamp is a lookout who sees less.** It uses the vigía's own call (the mark at the edge, `early`), 1.5 s against 2, only by night and only for rocks and debris: a lamp shows what is on the water, not a fin or a cloud. The longer of the two holds, so watching is still worth a rider. Its light is a fixed light of `LightKeeper`, as the generator's, so every peer draws it from what it knows.

**D10. The pot stays on the stove.** `el-cajon` (2026-12-12, its design's decision 1) made the second can part of the price ("a real choice"), but nothing told the player, the note said "el caldero cocina encima", and no requirement asks for two. The can they paid with is the pot. With a pot on it from the start, a cold stove has to be lit under it, so a stick in hand now lights and an empty hand takes the pot. If the price should stay two cans, it is one line in `raft.gd` and the note must say so.

**D11. Text where text was wrong.** Loot, weather weights and what a companion does are somebody else's numbers. Hints name what the island is sure to lay, and what is likely as likely ("a lo mejor dos"). Ramón says what `CrossingDrift` does: a rider aboard cuts the push to a quarter, and paddling against it changes nothing, so he does not order it.

## What changes for the balance

Written down, not tuned here: a paid tow is now worth what it says (−60 % and −35 % of a crossing, which also carries fewer beats, less energy and less time for the cutter's window); the beam halves the Stream route's push too; a full bag loses less; the fogón costs a rope and the loan of a can.

## Solo

No rule here needs a second rider. The Stream asks one player for all three, as before; the lamp calls with nobody free to watch, which is when a lone rider wants it; what floats is taken from the deck or in the water by the one who dropped it.

## Reference games

`reference/` is not cloned where this was built, so no file of Shattered Pixel Dungeon, Brogue CE or DCSS was read for it, and none is cited. From our own notes on Don't Starve Together (`docs/REFERENCE_DST.md`, "Falling overboard"; the wiki page is *Drowning*): who goes overboard there drops what they hold. `lo-que-se-lleva-el-mar` had borrowed that, and D8 extends our own rule for it. The rest is keeping our own word and borrows nothing.
