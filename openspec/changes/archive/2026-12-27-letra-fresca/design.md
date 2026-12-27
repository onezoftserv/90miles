## Context

What people say already goes by turns: `RecuerdosKeeper.heard_before`, `OtrosOjos.next_of`, `CoopSession.way_of` and `LineWays` show each player the way they have not read. What is written on a board, a page or a wall was outside that memory. Forty whole runs (`tests/manual`, the sheets of the reading) gave the counts used below.

## Decisions

- **D1. The page goes on where the runs before left it.** `Lectura` remembers a page as `<text>_<page>` in the same list as everything else. In co-op each reader has their own place in the diary, so two people at one book may read different pages. The page with the recipe is a clue, not a page by turns, and does not change.
- **D2. A sign is known by its plain words.** `Letreros` finds the ways of a sign from the words on the note, so neither the island nor the network carries anything new: the island's text, its hash and what a guest receives are what they were, and only the note of whoever reads changes. The other texts live beside the plain one, in the data: `more_texts` on an island's sign, `more_signs` on a camp and a POI, `more_descriptions` on a set piece. A `text_id` lets two boards that say the same (the twin cays, the sticks in the fishing village) count as one.
- **D3. The same in one run.** The first reading of a run chooses, `RecuerdosKeeper.signs_read` keeps the choice, and it goes with the run to disk and back. A player who walks back to the board to check the raft's parts finds the board they read.
- **D4. Every way teaches the same.** The wood, the tubes and the rope, the ninety miles north, the night or the squall, the light and what to do under it, the stingrays: each is in every way of its sign, and a test holds it. What is painted on a wall stays word for word, because it is what the player sees on the wall; only what somebody scratched under it changes.
- **D5. Which signs got a second text.** By how many of the forty sheets met them: the twin cays' channel 11, the antenna 9, the pole of the names 8, the dead lighthouse 8, the fridge 7, the blue hole 6. Left with one: the bus stop 4, the billboard 3, the ranch 3, the buoy's mast 3, the names on hulls and the rest: one run in ten, or fewer. The slogans of island 5 have a table of their own and already change.
- **D6. The slogan's long tail is the first one's.** The first slogan a player reads in a run says somebody painted it small and with a fat brush; the ones after say what, by the same brush. Which one was first is what the run already keeps (`kept_rows`).
- **D7. Back on a cay is always after a capture.** Looking for the ways to land twice on one cay gave only one: the coast guard sends the party back. So all six ways may name the guard. It is a note under the page that is there, not a new line of the island, and by turns. Island 1 has none: its page is the promise, Rodríguez has just spoken and the kitchen gives its own two notices. A stop has two or three cays: sent back to another one of the same stop, the party has not been there, and that cay writes its own line.
- **D8. Let go is known by where the party lands.** The capture leaves its flag and the party lands further on instead of further back. That covers the plea, the favour and the scene with Marisol without asking any of them.
- **D9. The run after a landing has a page of its own.** The promise and one line more do not fit the card, so the second line is the next page, under the same header. It comes only when the run before ended on land. A run gone on with after closing the game does not count itself.
- **D10. The last page says the papers' joke once.** The epilogue says it (the papers swim slower than we do) and the notebook's landing talks about the sand. The ending for one player tells the player what they do, in "tú", so its line is "Pisas arena... más despacio que tú". The gull skipped the line, in the four endings.
- **D11. The cook knows you from the second capture.** The bread and the bag go by turns with the plain words first. The ways where she recognizes you are second and third, so no first capture ever meets them.
- **D12. Three keepsakes say they helped, and those three have three ways.** The knot, the piece of the map and the feather. The rest work in silence, or have their own way of showing it.
- **D13. A note says whose it is.** The ending reads the notes about companions one after the other, and seven of them had no subject.

## Reference games

These are what earlier changes noted from them; nothing new was read for this one.

- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several texts for one event, drawn by chance. Borrowed: several texts. Rejected: chance, which repeats by luck; here the oldest read comes back.
- Shattered Pixel Dungeon and Brogue CE (noted in `por-que-vinieron`): what must be seen at once does not change its looks. Kept: the painted words and what a sign teaches (D4).
- Don't Starve Together (wiki *Hounds*, same note): the coming danger is always announced in the same words. Kept for the light and the stingrays, whose instruction is the same in every way.

No code or text was taken from any of them.

## Risks

- Two players at one board may read different things and argue about it. The lesson is the same in both.
- A run gone on with after closing the game shows the note of the last landing again, and it may be another of the six ways: the card is drawn again, and that the player read one is remembered.
- Someone who learned a sign's words from a guide finds others. The picture on the ground, and what to do, are the same.
