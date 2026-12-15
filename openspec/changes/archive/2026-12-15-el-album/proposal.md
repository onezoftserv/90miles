# Proposal: el-album

## Why

Nothing carries from one run to the next except the libreta's one-line note (adversarial review: "no run arc, nothing carried between runs"). Don't Starve Together keeps a scrapbook across worlds: every creature you have met gets a page, and the first time you inspect a thing your character says a line about it. That line is the game teaching you, in a voice, without a tutorial. Our creatures have tells, but nobody says a word about them when you first meet them, and the apuntes (watch a creature unseen for ten seconds) start from zero every run.

The owner also asked for DST's HUD, text and animation patterns. The patterns used here are the first-sight line said by the character who saw it, held long enough to read, and a single count on the summary screen.

## What Changes

- **Sight lines** (`CreatureData.sight_line_es`/`sight_line_en`, Codex group): one handwritten line per creature kind, in Cuban voice (13 kinds, morena and el tigre included).
- **El álbum** (`Perfil`, section `album` of `user://perfil.cfg`): the kinds this machine's players have ever seen, noted (an apunte written), and killed. It is kept across runs and never reset by a loss.
- **`AlbumKeeper`** (beside the libreta keeper, local to each peer like it):
  - It looks round every 0.25 s within 7 tiles of the local player. The first time ever a kind is seen, the one who saw it says its sight line in a speech bubble, held 1.5 s plus one second per 15 characters, at most one line a second.
  - A kind already noted in an earlier run is watched in half the time (`Apuntes.known`, ×0.5 of the 10 s).
  - At the end of a run it keeps the run's kills and puts "Álbum: N de M" on the summary screen.

So the second run starts knowing what the first run learned: faster notes, and the album fills up as you go deeper.

## Solo

Everything works for one player, offline. `test_el_album.gd` runs with exactly one player.

## Calls made without the owner

1. The album is per install, like the libreta note: each peer keeps its own in its own `perfil.cfg`, and the line is drawn on that peer's screen only (it is that player's thought, and nothing is sent). Kills come from this peer's run record, so a client's album keeps seen and noted kinds only.
2. The line is said once per kind, ever, not once per run: a repeated line stops being read by the third run.
3. Known notes are watched in half the time rather than given for free: watching is still the verb.
4. There is no album page yet. The count on the summary screen is the first step; a page in the libreta with every kind's line is a later change.
5. The morena and el tigre apuntes rows were added here too (the apuntes table must cover every creature kind): the moray's perk marks its hole while it waits, and the tiger's marks it when it starts to circle.
