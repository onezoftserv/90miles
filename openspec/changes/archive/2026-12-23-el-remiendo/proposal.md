# el-remiendo

## Why

v1 goes out as a zip that nobody can call back. The first week a player will find a crash, and then a small patch has to reach everybody without costing anybody a run, a Recuerdo or the friend they play with. The game was made ready for that (`nos-entendemos`: a newer copy names the older ones it may meet), but nobody had tried it, and the tools could not do it: the Build's button had no way to name an older copy, a fix made apart from main's new work got a version with a tail, and nothing opened one version's saves with the next.

It was rehearsed on 2026-12-23 with two real copies, one with a fault put in on purpose. The game held in every case. What was missing were the tools and the written steps.

## What Changes

- **v1 is mended on a branch of its own, `v1`.** Its copies are numbered like main's (`1.0.1652`), and a build refuses to start while main and `v1` say the same number, because two different copies could share a version.
- **The Build has a box for the versions players already have**, six at most. It makes each one again from its commit and tries the new copy against it.
- **The try covers what a player keeps.** The older copy plays four whole runs and is closed in the middle of another; the new one, on the same computer, has to read the same profile and go on with that run. Then the two play a whole run together, each hosting once, as before.
- **A version leads to its commit** (`build.py --which 1.0.1650`), for a player's report.
- **The steps are written** for the owner, who does not program, and for the Claude that writes the patch (`docs/release/README.md`). The day of the release is gone through again with the same eyes. Beside them, ten answers for the comments, in both languages.
- LEAME.txt, the guide and the pages stop saying three things too strongly: that Smart App Control never lets the game open, that godot.log is always there, and that a friend gets their things back from any computer.

## Impact

- Specs: `build-verification`.
- No rule of the game changes, and no message or synced value. Works with exactly 1 player, offline: the saves tried are a solo player's.
