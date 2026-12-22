# Design: desde-el-cayo

## Decisions

**D1. An island, not a stage.** The ramp's stage says how hard the sea is, and both opening islands are 0 on purpose. "From the coast cay on" is a place in the journey, so the encounters name one (`EncounterTuning.from_island`, counted from 1), and the crossing already knew it (the bale's dice read it). Moving the ramp to start at the coast cay would have mended this too, and made every crossing after it longer and rougher.

**D2. The first crossing stays empty.** It teaches the raft, the paddle and the rocks. That was the reason for the rule, and it stands.

**D3. The chances stay, and so does the cutter.** Leaving the coast cay is stage 0, so each encounter comes at its base chance: castaway 12%, turtle 10%, dolphins 10%, another raft 15%. Over 2,000 runs somebody is dealt to 41% of those crossings. That crossing is also the one the coast guard's cutter closes, and its 29 seconds clear every other beat, so somebody is met on 22% (44% leaving island 3, 47% and 51% after). Left so: the cutter is that crossing's event, and a castaway in its beam would be one thing too many. Putting an encounter back outside the window was looked at and left out; it would make the busiest early crossing busier.

**D4. No other beat moves.** The dice of an encounter that could not come were rolled all the same, so the only new thing in a run's second crossing is the encounter itself. The gap it takes is one the waterspout and the sargassum can no longer have, and those are rolled after it.

## What it costs

Nothing to speak of. The careful bot alone (`--policies=attentive --sight=11`, seeds 1 to 80, each played on the same tree with the encounters starting at island 2 and at island 3) landed 55 of 80 with this change and 52 of 80 without. Ten of the 80 runs differ at all. Three of those landed instead of losing and none the other way, which three coins would do one time in eight. The bot takes most of what drifts within reach of the deck and never paddles over for it, so a player who does will gain a little more. A party of four and a novice were not measured. No difficulty number was touched.

## What other games do

- **Shattered Pixel Dungeon** (`Ghost.java`, `Quest.spawn`; `Wandmaker.java`, `Quest.spawnRoom`): the ghost is asked for from floor 2 on, by the floor's own number, and the first floor never has one. Borrowed: the opening stretch is kept clear by its place. Rejected: a chance that climbs until the meeting is certain; ours stay rare, and a run may meet nobody.
- **Brogue CE** (`Rogue.h`, `minLevel` of a horde and `depthRange` of a machine; `Monsters.c`, `pickHordeType`): every group of monsters and every special room carries the first and last depth it may appear at, in the same table as its frequency. Borrowed: the first place is a field of the thing itself, beside its chance. Rejected: a last depth; nothing here needs one.
- **DCSS** (`docs/develop/levels/syntax.txt`, `DEPTH:`): a vault says where it may be used and stays apart from how hard that place is. Borrowed: place and difficulty are two numbers.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Boat building" and the notes after it): the sea there is one open map a player sails when they are ready, and our notes name no first stretch kept quiet. Nothing borrowed: our crossings come in a fixed order, and the first is a lesson.

## Solo

One player offline meets the same people at the same chances; a hold from the deck is all any of them asks. The new test sails it alone, through the shell.
