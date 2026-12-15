# Proposal: cabos-sueltos

## Why

Three crafting leftovers are open in `TASKS.md` (wave 2's "Open from wave 2" line), and the 90miles project listed them as free for the Duet chat on 2026-12-14:

- `recetas-de-oficio` 5.4: only two of the six background recipes can be learned in a run (Ramón teaches salting the catch, the mechanic's page teaches caulking). The other four (suero casero, agua de sereno, maracas de coco, pala de campaña) are locked to their background for the whole run.
- `vela-de-lona` 3.3 and `lo-pesao`'s note: a raft carries up to ten fittings, but its fittings line is one 30-glyph line, so the fourth name is cut off mid-word.
- The crafting list sizes its rows to the highlighted recipe's detail lines. Pointing at a row near the bottom whose recipe has more lines shrinks the rows and scrolls the list, so a different row slides under the pointer.

## What changes

- **The other four recipes are taught** by four found pages, laid like the mechanic's page (data only): the clinic's prescription (suero casero) by the flotsam line from island 4, the teacher's notebook (agua de sereno) by the limestone cave from island 4, the songbook (maracas de coco) by the palm grove from island 4, and the reservist's manual (pala de campaña) by the empty raft from island 5. Each is read in 2 s, teaches its recipe to the reader, and stays in the bag to hand on. Island 5 is always the reef or the storm key, so each page also has a row beside a point every storm key has (the casuarinas or its flotsam line), and the teacher's notebook one by the palm grove for the blue-hole reef, which has no cave: every run lays all four by island 5.
- **A long fittings line wraps**: the raft's fittings go onto at most two lines, whole names only; the names that do not fit become a count ("Farol · Fogón de lata · +4"). The launch prompt and the raft's list both use it.
- **Rows stay put under the pointer**: the crafting list leaves room for the longest listed recipe's detail lines, whichever row is highlighted, so moving the highlight never moves a row.

## Capabilities

### Modified
- `crafting-inventory`: "The other four background recipes are taught" (added).
- `inventory-hud`: "The raft's prompt shows its state" (two fittings lines and a count), "Rows stay put under the pointer" (added).

## Impact

Four item files with hand-drawn icons, four rows in `found_pages.tres`, one HUD text line (`raft_fitting_more`), `interact_prompt.gd` (`raft_fittings_lines`) and `craft_list.gd` (the detail room). No networking change: the pages are ordinary pick-ups, the read is the existing TEACH_RECIPE effect, and both list fixes are drawing only. `hand_work.gd` is not touched.

Solo: everything here is one player's; the pages need nobody else, and no recipe a run needs to win is gated by them.
