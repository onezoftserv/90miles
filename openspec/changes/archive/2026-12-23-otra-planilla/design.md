## Context

`CaptureScene` resolves `la_captura` on the host: for each part (open, act, plea, outcome) the entry with the highest priority whose conditions hold, in the file's order among equals. The lines go to every peer by id. `YaDicho` keeps on each player's body the lines their profile heard in earlier runs, and `RecuerdosKeeper.note_said` adds this run's when the run ends.

## Decisions

- **D1. A way is a second entry with the same state, priority and conditions.** `NpcTalk` already reads a greeting so. Nobody ashore has to learn a new kind of data, and a file without second ways plays as it did.
- **D2. The host's player decides for the party.** All must read one scene, so one memory chooses. The endings do the same (`cada-llegada-su-cuento`). A guest may hear a way twice; in solo the only player is the host.
- **D3. Part by part, not whole scripts.** Three openings, three reports, three ways to be found and three outcomes give a different scene every time out of few lines. So no line may lean on which way of another part was said.
- **D4. A way is known by the first line the party hears.** One player and several hear different lines of one entry, so the first line whose conditions hold stands for the entry. This run's lines count as later than any earlier run's. `RecuerdosKeeper` answers how lately a line was heard, because its list is kept with a run that is left for later; the scene asks it through a `Callable`, as it can not name it.
- **D5. The report stays formal.** The ids of its lines end in `_acta`, and `test_capture_data` holds every one of them to Spanish without contractions.
- **D6. What happens once is said once.** Marisol's plea, the stolen dinghy, Caridad's letter and the first meeting keep one way: a player sees them once a run at the most, or never again.
- **D7. The effects are the same objects.** A second way of an outcome points to the effects of the first, and a test compares them, so the words can never change what a capture takes.

- **D8. The car is sunk once.** Its outcome held for the rest of the run, on any raft, because the flag of having crossed in it stays. With a second way he would have told of sinking it twice, so both scenes ask that it is not sunk yet.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- Don't Starve Together ("Lore in fragments" in `docs/REFERENCE_DST.md`, noted in `guardacostas-capture`): lines that change on a repeat meeting. Borrowed there for the second capture, and here for every one after it.
- DCSS (`mon-speak.cc`, `dat/database/monspeak.txt`, noted in `nadie-empieza-de-cero`): each speech is a weighted draw from a pool, with no memory. Borrowed: the pool. Rejected: the draw, which repeats one of three a third of the time.
- Shattered Pixel Dungeon (`Ghost.java`, `Shopkeeper.java`, noted in `te-conozco`): what a person says depends on who stands there. Kept: the condition comes first, and the ways only choose among equals.
- Brogue CE (noted in `nadie-empieza-de-cero`): only scores outlive a run. Rejected.

No code or text was taken from any of them.

## Risks

- A test that waits for one exact line on a second capture may now meet another way. The two that did now ask for the part, not the words.
- About five more places a capture in the 600 lines a profile remembers.
