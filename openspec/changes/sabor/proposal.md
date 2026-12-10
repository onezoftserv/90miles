# Proposal: sabor

## Why

The Músico's skill line says "su música le levanta el ánimo al grupo", and until now that was a pair of maracas anyone could shake for +8 Ánimo. The DST study ("Sabor", engagement review, perks) asks for a role that leans on the others: the songs should be earned by the party's hard work near him, so a Músico wants to stand where people build, paddle and mend, and the party wants him there.

## What changes

- A **Sabor** meter on the Músico (host state, 0 to 100). It fills while teammates within 8 tiles work hard (the bench, a build site, a mend, a paddle on a crossing) and, slower, while he works himself. After a minute with nobody working it falls slowly.
- **Three songs**, named after styles only (son, guaguancó, bolero; no real song, no lyrics), opened at 30, 60 and 100. Playing the maracas starts the best song the meter opens and spends that song's threshold. While it lasts, everyone within 8 tiles of him (riders of his crossing always) gains what it gives: the son Ánimo, the guaguancó Ánimo and faster work, the bolero Ánimo, energy and faster work.
- Every peer sees him call the song out in a bubble; only his own screen draws the small mark under his feet (one pip per song).
- Every number is in `game/resources/sabor_tuning.tres`.

## Solo

A lone Músico has no teammate to fill the meter: his own work fills it at the slower own-work rate (0.6 against 1.5 a second), so with exactly one player offline he still earns and plays every song, and its gifts land on him.

## Out of scope

- Choosing which song to play (the best open one plays), an audible tune (no cue is played; see design), and songs that touch creatures or the patrol. The maracas' own noise still carries to the patrol boat as before.
