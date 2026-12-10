# Proposal: candado-de-domino

## Why

Islands hold things to pick up and things to fight. They hold nothing to work out. A locked box with a domino padlock is a small puzzle with a loud shortcut: read the note somebody left nearby and open it without a sound, or put a tool to it and let the whole cay hear. It is the stealth trade-off in one object, and it is where the junk worth trading comes from.

## What changes

- **A locked box** stands on islands 4 and 6 (data), on a free cell away from the landing, picked from the run seed. It is drawn from simple shapes; no new art.
- **The lock is three domino tiles**, each from the blank to the six. The code is rolled on the host from the run seed and the island's number and never leaves the host.
- **The clue** is a note a few tiles from the box, read in the existing sign-note window. It names the three tiles in order, in one of three handwritten voices (es + en), with the numbers as words ("la blanca", "el tres").
- **Trying it.** A tap on the lock opens a small dial panel (HUD window kit) for that player: turn each tile, set it, and after the last the host scores the try and answers that player alone: how many tiles are in place and how many are right but out of place. So the box can also be worked out without the clue, slowly. The right code opens it without a sound.
- **Forcing it.** With pliers or a machete in hand the hold is the tool's (8 s with pliers, 10 s with a machete, one use of wear). While the hold runs the host makes a noise of 10 tiles at the box every 2 s, which the patrol hears by its own noise rule.
- **What it holds** comes from a data table: 3 weighted picks out of ten entries (chavitos, a ration book, a spark plug, a fuel hose, rum, canned food, a lighter, nails, rope, cloth), drawn from the seed and dropped as pick-ups at the box, once per run.

## Solo

One offline player reads the clue, dials the code or forces the lock alone. No rule needs a teammate. In co-op any player may try; the box opens once for the party.

## Calls made without the owner

1. The clue always tells the whole code. The scoring of tries is for players who miss the note or want to play it as a guessing game.
2. Tries are free but rate-limited (0.5 s) on the host.
3. The box is not a container to carry: it opens where it stands.
4. The clue texts name no real person; "abuelo" is nobody.
