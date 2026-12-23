# Design

## What the rehearsal showed

Two Linux copies made by `build.py` from two commits: the older closes when the libreta is opened (`OS.crash`), the newer does not. A bot and a script played them as a person would, through the menus.

| Case | Result |
| --- | --- |
| The older copy closes in a run | The next launch says so on the title; the text of "Contar un fallo" has the version, the island and the line of the script that failed |
| The newer copy opened over those saves | Same profile, value by value; the run goes on at the same island and day, with the same bag |
| Back to the older copy | It reads what the newer one wrote |
| The newer copy finishes that run | Landed; the landing, the points and the keepsakes are added to the profile |
| Newer and older, the newer names the older | They play, whoever hosts, also in a party's run the older copy had kept |
| Newer and older, nobody names anybody | The friend stays at the join screen, which says both versions and who needs the new download |

## Decisions

- **D1. A branch for v1, not main.** Main gets 1.5's and v2's work from the day after. A fix made there would bring all of it along, and with it the changes to messages and content that stop a copy from naming the older one. The branch leaves from the released commit, so the fix is the only difference.
- **D2. Two lines, two numbers.** The version is the project's number and a count of commits, and both lines count from the same history. If both said 1.0, two different copies could both be `1.0.1652`, and their players would read "no son la misma copia" with the same number in front of them. So main's number rises after the release, and `commit_version` refuses a commit that is on only one of them while the two agree. The commits main got before its number rose still say 1.0, so a version is looked for on `v1` first: there it is a fix that players have. Nothing can refuse before the branch exists, so it is made the day of the release. Rejected: a number written by hand for each fix (forgotten the day it matters).
- **D3. The older copy is made again from its commit.** The same commit, the same Godot (pinned) and the same tool give the same game. Rejected: downloading the released zip. It needs the release to exist, so it could not be tried before the day, and the Build would need to know where it is.
- **D4. The box takes versions, not tags.** It is what a player's report says, what the title shows and what the zip is called. `commit_of` finds it down the first parents of each line, where the count only grows.
- **D5. The profile is compared as read, not as written.** Two versions may write the same thing differently, and a newer one may add a section. So each copy prints what it read, field by field, and every field the older one knows has to be the same.
- **D6. The past is a real one.** A profile of zeros proves nothing. The bot plays four runs in the older copy (`career.tscn`), the first as a novice, and spends the points in Recuerdos; the check fails if none of them landed or nothing was bought. With the rest of the saves' check it takes two and a half minutes here, beside sixteen for the two co-op runs.
- **D7. A test script an older copy cannot read fails at once.** The test scripts come from the newer checkout. When one named a class the copies did not have, both programs stood still, and would have until the time limit of 38 minutes. Now it fails in seconds and names the word.
- **D8. A tenth of health of tolerance after a cut.** Since `bien-comio-y-dormio` a well fed body mends 0.1 a second, so the next launch may read a hair more than the file had. Each wound the check deals is 0.2, so one given back is still caught.
- **D9. Six versions at most in the box.** Each is two whole runs. Measured on GitHub's Windows machine on 2026-12-23 with one version in the box: 17 minutes for its saves and the two runs, and 29 for the whole Build, so six are about two hours. Rejected: a Windows machine for each, until somebody needs it: with three fixes in the first month the box has three.

## What is not covered

- A party's kept run between two versions is not in the Build. It was tried by hand, in both directions.
- Nothing here was tried with a real release, because there is none: the branch `v1` exists only in the tests.

## References

- Don't Starve Together (`docs/REFERENCE_DST.md`, "Client-hosted and dedicated servers"): our notes do not say what it does when a friend has another version; Steam updates everybody by itself, which we do not have in v1.
- Brogue CE (`Recordings.c`, `getPatchVersion` and the check in `initRecording`'s header; `GlobalsBrogue.c`, `BROGUE_PATCH_VERSION_PATTERN`): a save opens only in the same minor version with an equal or later patch, and says both versions when it does not. Borrowed: a patch is by definition what an older save still opens with, so that is what the Build tries. Rejected: refusing the way back, because ours works and a player who dislikes a fix can return.
- Shattered Pixel Dungeon (`Level.restoreFromBundle`, `Dungeon.preview`): each save carries its version, and one from before a named release is refused as an old save. Ours carries it too (`la-bitacora-larga`), and v1 has no older release to refuse.
- DCSS: not consulted, because its players mostly play on servers that update for them.
