## Context

What `donde-caimos` and `tres-luces` leave ready (their specs; the reading of today's endings is in the project files, `v2-specs/facts/i2`):

- A place is a dialogue file, a picture file and its name in a list. The number deals three different ones; the host's own count says which of its two scenes is due; the flag `donde:<place>:<scene>` takes it to everybody.
- Each has a hint and a short name for its light, and the longest three hints must fit two rows of 312 pixels.
- "Finales" says in one line which places are known, over the last trips.
- The golf course's lawn, the coffee window's sidewalk, and the pictures' tint and rows can be used again. `boda_arco.png`, `boda_mesa.png`, `boda_radio.png`, `raft.png` and `silla.png` are the game's. The hotel's pool that exists (`piscina_frames.tres`) is green and broken, on purpose.
- The libreta reads back one of four lines on landing, and one of them says "No había" of the line it was looking for.

## Goals / Non-Goals

**Goals:** eight places that nobody confuses in a thumbnail or by their light; each with a joke of its own, two scenes long; no rule and no field that the first four do not have.

**Non-Goals:** a ninth; places that depend on who came or in what; a place that gives anything; walking in one; the hotel of *Todo incluido*, which is an island.

## Decisions

- **D1. The pool has both of the plan's jokes and the line takes the free place.** The plan had a hotel pool and, apart, a water aerobics class: two pools, one drawing and one thumbnail. They are the two scenes of one place now. The eighth is something the plan did not have: people who camp outside a store, for a phone, when they already have one. The game has been joking about lines since its first island (the bread, the water, the gas). Arriving and finding one that people are in because they like it is where that joke was going.
- **D2. A line at the store and not a supermarket.** Shelves with forty kinds of cereal are the scene everybody has already seen, and it laughs at whoever arrives. In the line, whoever arrives is the one who knows how it is done.
- **D3. Nobody is laughed at for being wet.** The movie's people do not recognise the real thing in front of them, the hotel thinks it is a guest, the class thinks it is late, the family thinks it is somebody's cousin. In all four the mistake is the place's and it is a welcome: you are let in because nobody there can imagine where you come from.
- **D4. Two of the hints are voices.** «¿El último?» and «¡Corten!» say in one word what a smell would need five for, and neither makes the row longer: in Spanish the longest three are still three of the first four. They are written, as all of them are: no sound is new.
- **D5. Three of eight, all with the same chance.** With four, whoever steers for the light they do not know has them all by the fourth landing and whoever goes straight on by the seventh. With eight, by the tenth and the twentieth (middle of 20,000 pretend careers). So at run 20, some twelve landings in, a careful player who chooses has just seen the last one (84 of 100; the rest lack one) and has most of the second scenes to go, and whoever goes straight on still has one or two places. Leaving out the last one landed at was tried on paper and dropped: the number cannot know it (it is the same for everybody, `donde-caimos` D4), and with three lights there are always two others.
- **D6. The names on "Finales" are the short ones.** Eight full names would be five rows. Even the short ones take three in Spanish and four in English, in the trips' own column. The list below shows what still fits of its seven, and always the newest trip: whoever knows the eight has read the rest of that list many times.
- **D7. One line of v1's libreta is rewritten.** "I looked for the line. There wasn't one" is read a page after standing in one. Hiding it for that place would be a rule for one line. Asking who was last is as good a joke and is true everywhere.
- **D8. A raft in a picture that draws no vessels.** The movie's is a prop on the sand, new and lit, and the page before names it. The rule was there so that nobody sees whole a raft that came apart; this one never was anybody's. Nor do the words call it another one: whoever swam in has none.
- **D9. How it looks is drawn already.** The four pictures, the two looks and the four groups of lights are in `docs/v2/art/`, at their real size, each with the rows that copy it in. The scale, the tint, where the caption starts and who gets a look are decided there for the eight places at once.

## References

- **Shattered Pixel Dungeon** (`SpecialRoom.java`, `initForRun` and `useType`): the special rooms of a run come from a shuffled list, and the one used goes to the end, so none repeats until the others have had a turn. It is the best rule for this, and it cannot be ours: that list lives in one run and ours would have to live in a profile, which a number shared by several people cannot read. What does the same here is that there are three lights and you choose.
- **DCSS** (`dat/des/portals/bazaar.des`): one kind of place with dozens of maps under one name, each with its own joke. Borrowed: more of the same kind costs text and drawing and no new rule. Rejected: giving some a smaller chance than others; a place seen once in fifty landings is a place nobody sees.
- **Brogue CE** (`Rogue.h`, the areas `MT_CAMP_AREA`, `MT_REMNANT_AREA`, `MT_IDYLL_AREA`): small scenes that mean something and do nothing. Taken as it is: nothing here gives a point.
- **Don't Starve Together** has no landing (our `docs/REFERENCE_DST.md`). Nothing to take.

## Risks / Trade-offs

- **Too much text for a player who lands seldom.** A novice may never see these. They cost nobody anything, and that is why they are twelfth.
- **The birthday and Felo's plaster cake** can meet in one run: the picture's cake is a real one, and no line of the place speaks of a cake. Felo's last page may, about his own, and both stay true.
- **A class of retired ladies** could turn into laughing at them. They are the only ones in the eight places who are in better shape than whoever arrives, and the lines keep it so.
- **Two looks more.** A picture draws all its hosts standing, so only who stands has one: the man with the towels and the lady with the list. Everybody else is painted in the sheet of their place.
