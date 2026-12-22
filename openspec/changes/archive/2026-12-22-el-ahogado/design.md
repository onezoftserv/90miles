# Design: el-ahogado

## Context

See proposal.md for why. What this builds on:

- **Set pieces with choices** (`la-balsa-en-la-sala`) and choices that take time (`la-cola`): the site on every peer, the panel, the wait on the clock, the run flag a choice leaves.
- **The ship's plan** (`el-casco-por-dentro`, `el-cofre-del-capitan`): `HullPlanData` names what stands aboard.
- **Found texts** (`Lectura`), **found pages** (`FoundPages`), **epilogue lines** through an NPC's ending roles (`la-boda`'s couple).

## Goals / Non-Goals

**Goals:** a body that asks the player for one honest decision, a text that is short enough to be read, and a line at the end that remembers.

**Non-Goals:** a second digging system (the funeral's grave wants sand and a shovel; this is rock); a use for the letters other than reading and delivering them; a companion's line about him; the run bot stopping there.

## Decisions

**D1. Where he lies is worked out, not generated.** The plan lists `shore_pieces`. When an island with a ship is furnished, each peer looks for the shore nearest the ship's camp: rock or beach with water on a side, two tiles clear of the ship (her north wall is drawn over what lies against it), with nothing standing or lying on the cell or on either side of it. Every peer has the same island, so every peer finds the same cell. On the eight seeds the tests build he is 10 to 23 steps from the camp.
- **Rejected:** a row in the generator. It would move every later roll of the island and re-deal the reef for one body.

**D2. Two choices, and the difference is time and strength.**
- Both give the letters. The choice is not about loot: it is whether the party spends 45 s of its day and 20 Energía on a stranger. Whoever does is paid in Ánimo, and whoever does not pays in it.
- 45 s runs on the clock with the piece left open, so a party can start the stones, go and work, and come back for the last one. Below 25 Energía the stones are refused, with the reason.
- He is covered with stones because the shore is rock: no shovel, no spadefuls, and the funeral stays the scene it is.
- **Borrowed:** SPD's `Bones.java` leaves a past hero's belongings in their remains, and `CorpseDust` makes taking from a grave cost something afterwards. DST's failed-survivor skeletons (wiki page "Set Pieces") lie with their gear and are never traps, and its graves (wiki page "Grave") cost sanity to dig up. Ours is the same trade in one press, with the decent way out on the same card.
- **Rejected:** SPD's wraiths and DST's ghosts at the grave: nobody on this island is haunted by anything supernatural. Brogue and DCSS have no body to be decent to: their dead are decoration (Brogue's bones, DCSS's corpses, which are food or raw material), so there was nothing to borrow.

**D3. An effect's own conditions hold in a choice.** The watch goes to a party with Yunior in it that has not found the watch. A favour's reward already reads its conditions (`NpcKeeper._pay`); a set piece's effect now does too. No other set piece had an effect with conditions, so nothing else changes.

**D4. One watch a run, wherever it turns up.** An empty raft may lay it on island 4 before the party gets here. A page that lays an item now leaves the run flag `found_page:<item>`, and the drowned man reads and sets the same flag. So the watch is never found twice, and never missed because the hull's old row was removed.

**D5. The letters.** Four from Oda in Hialeah and one from Nano that was never posted, written on the back of hers. All five are read in one go, in order, each short enough for the note card in both languages. They say what the design asked for (a sister who writes to someone who never arrived) through what she buys, forbids and gives up on forbidding. First names only, nobody real. In v2 the AI version may refer to the party's route; v1 is handwritten.

**D6. The ending.** He is an NPC entry with nothing but ending roles: no spawn rule, no talk. The two flags pick one of two lines in the credits of every ending where somebody lands. In *Devuelto* nobody reaches Hialeah, so there is none.

## Risks / Trade-offs

- [Ánimo for a grave could be farmed] → once a run, and it costs strength.
- [A party that misses him loses the watch's surest home] → he lies on the ship's own shore, in sight from the deck on most seeds, and an empty raft can still give it on another island.
- [`los-yates` has no ship on it] → no plan, no shore pieces, nothing to place.
