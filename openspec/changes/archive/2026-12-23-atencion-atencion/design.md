## Context

A boat's `alert_serial` and a squad's `squad_serial` tell every peer that something was called, and `alert_cause` what about; each peer reads the words from `PatrolData` in its own language. The cutter's lines are worked out each frame from the pass (`CrossingCutter.line_for`). `con-otros-ojos` already picks, for what a player says themselves, the way their profile has not seen.

## Decisions

- **D1. The first way is the plain one.** A newcomer learns what the boat wants from a sentence with nothing else in it. The jokes come once they know.
- **D2. Each screen remembers for itself.** The way is picked from the profile of whoever reads it (`RecuerdosKeeper.turn`), as with the player's own words. Friends who always play together have read the same lines, so they read the same next one; a friend on their first run reads the plain one beside a veteran who does not. The other way was one line for all from the run's seed. Rejected: chance repeats a line one time in six, and a newcomer would start with a joke.
- **D3. More ways are more data.** Lists that were lists grow (`give_up_lines`, `squad_*`, the cutter's pairs). A cause and a level of the watch keep their one plain line and gain a list beside it (`cause_more`, `vigil_more`), so nothing that reads the plain one changes. Ways are remembered by their place, so new ones go at the end.
- **D4. Every way names the thing.** Smoke is still smoke, and the second level still says that the coast will be searched. The player's orders on the raft ("The cutter, on the left!") keep one wording: they are read at a glance.
- **D5. A call nobody can read is not used up.** A player away from the island has no call window, so theirs waits.
- **D6. The session holds the question, not the answer.** `CoopSession.way_of` asks a `Callable` the memory sets. A creature's script that named `RecuerdosKeeper` would load the island, which loads the creature again, and the raft's site came out empty.
- **D7. Somebody aboard is a cause.** "Nothing to report" over a friend just caught was false and close to cruel, and with more ways it would have been a joke about a pelican. The boat's `alert_cause`, synced already, reads `PatrolData.TAKEN` as it gives up with a captive in the dinghy or aboard. The host knows it from the lists it keeps; a peer would have had to guess from who is missing.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`; `shout.cc` `monster_shout`, noted in `por-que-vinieron`): several texts for one shout, drawn by chance, and what alerted a monster is told as it happens. Borrowed: several texts, each with the reason. Rejected: chance.
- Shattered Pixel Dungeon (`actors/mobs/Mob.java` `notice`, noted in `por-que-vinieron`): a mark over whoever has noticed and no words. Rejected: here the words are the character.
- Brogue CE (`Monsters.c` `updateMonsterState`, same note): only the state is shown. Rejected for the same reason.
- Don't Starve Together (wiki *Hounds*, same note): the coming is announced by the character, always alike. Rejected.

No code or text was taken from any of them.

## Risks

- A joke could hide what the call is about. A test looks for the thing's name in each way, and every call still fits three rows.
- About twenty more places a run in the 600 lines a profile remembers. A run adds about a hundred, so five runs are still remembered whole.
