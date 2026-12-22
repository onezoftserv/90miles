# Design: los-que-se-quedan

## Context

The storm key's family (`el-ciclon`, `el-bote-amarrado`, `la-cama`) shelters the party, asks help with its boat, lends its bed and then asks them to stay. The follow-up was marked as the owner's because it adds an ending. The owner's standing word is to make such calls and record them, and this one takes nothing from the journey: it is optional, late, slow to trigger and said out loud first. So it is built, and this file records the calls.

## Reference games

The clones in `reference/` were not present in this session, so nothing here cites a file freshly read. From general knowledge of the genre: the roguelikes let a player leave the dungeon without the prize and end the run as something less than a win. That idea is borrowed: an early, honest end the game does not treat as a death. A score penalty for it is rejected, because nobody here is scored for giving up. Don't Starve Together has no such end to a stay, so nothing is taken from it.

## Decisions

**D1. A chair, not a dialogue choice.** The talk panel has no choice that a whole party answers. A fitting beside the house works like the bed and the generator (`PoiFittings`), can be walked away from, and uses the endings' own image: *Los que llegamos* leaves chairs empty, and here one is waiting.

**D2. Two conditions, both earned.** `huracan_paso` and `cama_familia_dormida`. A party that only passes through never sees the offer, and a tired one gets it with Rosita's explanation.

**D3. Everyone or nobody, and a word can be taken back.** Ending a teammate's run is the worst thing this could do. Every living player must hold for themselves. A vote or a host's decision is rejected. A downed or dropped player blocks it: the others help them up or wait out the drop, as the run's end already does.

**D4. No landing, no loss.** Counting it as a landing would make island 5 a cheaper win than island 6 (two Experiencia levels, the hard background, the landing keepsake). Counting it as a loss would ease the world as if they had died. So the level does not move. Points come from islands reached, as in every run, and the skills carried are a lost run's share.

**D5. Picked right after *Devuelto*.** Yunior's arrival ending is about Florida, so staying comes before it; he has his own line at the table, still looking for a signal to call his mother.

**D6. Companions stay too.** A living companion counts as arrived (`CompanionKeeper.fates`), including one who had asked to stay behind. Each has one handwritten line. The lost share one plate, as *Los que llegamos* shares its chair line.

**D7. Its picture shows the hosts.** `EndingArtData.hosts` draws NPCs whose place it is. Rosita is no survivor, so she is not in the party's rows.

## Risks

- A player ends a run by mistake: a 4 s hold, a prompt that says so and Rosita's line. Not tested by hand.
- A client that joins between two words does not see who has sat until the next word; the host still decides, so nothing wrong can happen.
