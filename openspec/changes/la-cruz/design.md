# Design: la-cruz

## Decisions

- **D1 The node.** A cross is an `AnimoPlace` (a flavour sign that carries an aura) with the sign look `sticks`, which the art kit already has, so no new art. `AnimoPlaces.raise_cross(at, line_id, kind)` stands it under the keeper on every peer; kinds are FALLEN (this run), RITE (planted by `luto`, nobody's grave: reading it writes nothing) and REMEMBERED (from the profile).
- **D2 The host decides.** On a body's `died` the host picks the epitaph (`duelo_lines.tres`, pool `epitaph`, by run seed, look slot, island number and how many crosses stand), works out the cell (`fell_cell`: none for a rider at sea, in the water or off the island's walkable ground) and raises the cross. Clients get `receive_cross(at, line_id, kind)` and look the text up by id; a joiner gets every cross after its island has loaded. With 1 player nothing is sent.
- **D3 The visit.** Reading is the existing local sign press. `LibretaKeeper` remembers the sign whose note opened and, when the note closes, asks `AnimoPlaces.visited`: a cross with a visit pool writes `note(key, line)` (once per key, so once per cross per run) and the card shows it after the note is put away, one paper at a time. Local to the reader; nothing is sent.
- **D4 The profile.** `Perfil` gains a `[cruz]` section (`layout`, `index`, `cell`, `line`) with `has_cruz`, `keep_cruz`, `clear_cruz`; the version stays 1 because an older build ignores the section and a profile without it reads as no cross. The keeper writes through the `Perfil` object the libreta's keeper already holds, so the path is the shell's (a scratch file in every test) and the run's last libreta line is saved with it. It is written only when the run has exactly one player and nobody was removed.
- **D5 The next run.** `LibretaKeeper._place_note` (each arrival) asks `AnimoPlaces.place_remembered(perfil)` on the host: the cross stands only on the island with the same layout id and number. A generated reef has other rows each run, so a cell that is no longer land falls back to the shore's rite point, then the first landing cell.

## Reference games

- **Don't Starve Together** (wiki pages *Skeleton*, *Grave*; our notes in `docs/REFERENCE_DST.md` on the "failed survivor" set pieces, and the DST study's "La cruz" row). Borrowed, in our own words: a death leaves a thing in the world at the place it happened, with a line of text. Rejected: naming the dead and the cause on it (ours names nobody and gives no cause), remains that can be dug up or hammered for loot, and any of its text.
- **Shattered Pixel Dungeon**: the previous character's remains wait in a later run with one of their things. Borrowed: one remembered death per profile, replaced by the next, found once. Rejected: an item reward for finding it (ours is a line in the notebook). `reference/` is not cloned in this checkout; from memory this is its `Bones` class (leave and get) and the remains heap type. To be confirmed by whoever next has the clones.
- **DCSS**: player ghosts from bones files are hostile; rejected outright, the dead are never an enemy here. Not read (no clones).
- **Brogue CE**: nothing comparable; nothing borrowed.

## Risks

- A cross beside a body that still lies there reads oddly in co-op. The body stays as today; the cross is offset to the cell's centre.
- The profile cross on a generated reef may not be where the player remembers. The fallback keeps it on the shore, which reads as intended.
- A cross stands wherever someone fell, so it can share a cell with a downed teammate, a pick-up or a fire. It is only looked at, so it ranks below every thing in reach (`AnimoPlaces.CROSS_PRIORITY` -1) and the drag, the revive and the pick-up keep the press; the player's own ground craft went one lower (`GroundCraft.PRIORITY` -2) so a cross is still read where a fogatica could be made (2026-12-10).
- Tests: every shell keeps its profile beside its scratch settings file, and all suites share that folder, so a lone death in one suite stood a cross on the next suite's sandbar. The GUT pre-run hook (`game/tests/hooks/pre_run.gd`) removes the scratch profile before each test (2026-12-10).
