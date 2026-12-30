## Context

Read in the code at `5f42786b`; the table of every read and write of the profile, with file and line, is in the project files (`v2-specs/facts/d2-run-kind.md`).

- **In:** the host's Experiencia level (`GameShell._build_run`); `RecuerdosKeeper.bring`, once, when a peer's own player appears (keepsakes, practice, recipes, bought help, plants, whom they know, what they have heard); the album's quicker notes (`AlbumKeeper.attach`); the cross (`AnimoPlaces.place_remembered`).
- **Out:** all through the one `Perfil` the run holds. Saved at once: animals seen and noted, places told, the cross kept and cleared. At the end: `LibretaKeeper.close_run`, then `AlbumKeeper.close_run`, `RecuerdosKeeper.close_run`, and last `Finales.close_run`, which writes the ending's name on the newest run in the log, whichever that is.
- A client sends what it brings **before** it knows anything of the run: its player appears first and the world state comes after.
- `Perfil.run_key` and the log's `run` are the seed, and `PerfilMerge` tells runs apart by it.
- `world_state` drops a key it does not know, with no error.

## Goals / Non-Goals

**Goals:** one place that says what each kind takes and gives; a normal run identical to today's; a field added to the profile next year is caught if nobody decided about it.

**Non-Goals:** any screen that starts a daily or a clave (`la-clave`, `lo-que-toca-hoy`); the dealt oficio (`el-oficio-que-te-toque`); the one counted try; the challenges.

## Decisions

- **D1. `RunKind`, static, beside `Experiencia`.** `enum Kind { NORMAL, DAILY, REPEATED, CLAVE }`, saved and sent as whole numbers: a new kind goes at the end, and no number is used twice. Three facts live in `session.world_state`: `kind`, `date` (20270314; 0 for none) and `run_id`. It answers `of(session)`, `date(session)`, `run_id(session)`, `brings(session)` (NORMAL) and `counts(session)` (NORMAL and DAILY). A number it does not know, from a later copy or a broken file, brings nothing and counts for nothing: the mistake that costs a player least.

| | NORMAL | DAILY | REPEATED | CLAVE |
| --- | --- | --- | --- | --- |
| Takes in what the profile won | yes | no | no | no |
| Counts for the profile | yes | yes | no | no |
| Leaves and finds the cross | yes | no | no | no |
| What you have seen, read and been told | yes | yes | yes | yes |

- **D2. Things and words are two lists.** Things stay home when the run does not bring: level (0), keepsakes, practice, recipes, bought help, plants, quicker notes, the cross. Words always come (`known_by`, `heard_before`) and always go (`album_seen`, `album_noted`, `places`, `keep_read`, `keep_heard`, and the book of `quien-es-el-ultimo`). A daily where Ramón treats an old friend as a stranger, or tells again what he told last night, is worse for everybody and fairer to nobody. The album's notes are words too, but having them makes the next ones *quicker*, and that is a thing.
- **D3. The host refuses the things; the client does not decide.** `CoopSession.request_carried` keeps its checks, then skips the things when the run does not bring, and takes the words. The client sends the same message as always, because when it sends it it does not know the kind. The quicker notes are the client's own, so it drops them when the world state arrives (`_on_world_state`).
- **D4. Steps are skipped; the profile is never muted.** Turning `Perfil.save()` off for a clave looks like one gate and is not one: the summary buys help and chooses keepsakes with the same object, and that save would write everything held in memory. So `LibretaKeeper.close_run` does, for every kind: the pages, `keep_read`, the album's count for the summary; and only when the run counts: `keep_win`, `keep_line`, `keep_mile`, `keep_run`, the album's kills, and the rest of `RecuerdosKeeper.close_run`, of which `keep_heard` moves before the question. When it does not count, the profile is saved once at the end, for the words.
- **D5. `Finales.close_run` asks too.** Without it, a clave's ending would be written on the run before it. The scene still plays; the ending is not listed as read, and there is no prize.
- **D6. Practice from where it began.** `Herencia.keep` measures what was earned from what the profile would have brought. In a daily nothing was brought, so a veteran's hour of fishing would come out as nothing (tried: 20 carried, 15 earned, landed, still 20). It is told whether the run brought, and counts from the oficio's own start when it did not.
- **D7. `run_id`.** Four bytes from `Crypto.generate_random_bytes`, 0 turned into 1: the only number of a run that must not come from its seed, and not from the machine's dice either (`la-misma-suerte` forbids them). It is what `Perfil.run_key` and the log's `run` hold from now on. The log also gets `seed` (one more name in `LOG_NUMBERS`), or nobody could ever give a friend the clave of an old run. A run kept before this change has no `run_id`: the seed is used, as before.
- **D8. One way in, spent at once.** `GameShell.next_run: Dictionary` (`kind`, `date`, `seed`) is set by whoever starts a trip, and `_build_run` reads and empties it. So a kind never sticks to the run after ("Otra vez" goes through the same door). First the kept run, then `next_run`, then the dice. `QuienSigue` chooses a number only for a normal run that nobody gave one.
- **D9. No older copy at the table.** `docs/v2/steam.md` lets a newer copy name older ones it plays with. An older guest would not know the kind: it would count a clave in its own profile. The release that first carries this names none.
- **D10. In the kept file, beside the run and not inside it.** `RunSave.about: Dictionary` is a third key next to `arrival` and `now`: `arrival` is made new at every island, and `now` only gives back what `worst()` copies. Later changes put more in it (the mile, the sittings). Its `FORMAT` stays 1 for a normal run and is 2 for any other: a v1 copy opened on a kept clave would read it as a normal run and pay for it. With 2 it sees no kept run at all. (Rule 4 of the Steam plan, "What v1 has to change".)
- **D11. The summary says it once.** With a run that does not count, the box "Para el próximo viaje" holds one line and nothing else: no level, no points, no prizes, no "closest thing to win". Its heading goes too, since nothing goes on to the next one. The Recuerdos button stays. The mile strip (`JourneyStrip`) of such a run compares with nothing: it keeps the mile and the words about this trip (landed, stayed, near land), and has no words about earlier ones (`FIRST`, `RECORD`, `SAME`, `SHORT_OF_IT`, `BEHIND`), no flag and no record sound; with none of those words left its line ends at «Milla 52 de 90.» It asks `RunSummary.counted`: `best_mile_before` stays 0 here, because `keep_mile` is skipped, and 0 reads today as a first run (a veteran would be told «Primera marca» after every clave).
- **D12. The log says the kind.** `RunTrail.standing()` (`contar-un-fallo`, #551) writes how a run stands with its seed; for a run that is not normal it writes the kind and the date too, or whoever reads a report would look for that island at level 5 with a veteran's bag.

## Built (2026-12-30): what the code of that day added

- **`QuienSigue` is not in yet** (`quien-es-el-ultimo`). When it comes: it chooses a number only for a normal run that `next_run` gave none, and its book (what has not come out for a long time) is words, so it is read and written in every kind.
- **The goal in turn** (`algo-que-querer`): `Recuerdos.turn_goal` writes the profile after a run, so a run that does not count skips it and names no goal.
- **Whoever was met** (`en-la-cosa`): a run given up or kept and replaced counts its meetings apart from `close_run`. `keep_people` and `people` ask the kind, so a kept clave has nobody to count.
- **The medals a run can tell of** (`la-medalla-avisa`): `goal_lines` and `completed` are empty in a run that does not count, or they would announce a keepsake that will not open.
- **A guest's own part** (`tu-parte-del-viaje`) is told apart by the run's name, not its number, or a clave of the same number would take a normal run's libreta and counts. A run that does not count writes its own part only where no other run's waits.
- **Pages of a run that does not count, given up:** `counts_now` is false, so it is never closed; `give_up` keeps its pages.
- **The older run in the backup.** Saving moves the file before to the backup, and a copy from before kinds would fall back on it past a file of format 2. The first save of a run that is not normal deletes a format 1 file first.
- **The log's end** (`RunSave.has_ended`) looks for the run's name. A clave writes no entry, so one whose game died on the summary is offered again; it counts for nothing either way.
- **The quicker notes** are set by `AlbumKeeper`, which hears the world state itself; `GameShell._on_world_state` does not change.

## References

- **Shattered Pixel Dungeon** (`Dungeon.daily`, `dailyReplay`, `customSeedText`; `Bones.leave`, `Bones.get`; `Badges.isUnlocked` and its `validate…` functions; `Rankings.submit`; `GamesInProgress.Info`): the closest there is. Borrowed: a typed seed opens no badge and touches no bones, a repeated daily is not ranked, and the list of kept games says which each is. Rejected: three flags read one by one in a dozen files, where forgetting one is a hole (ours is one question in one file); and its journal badges, which a typed seed does open.
- **DCSS** (`game-type.h` `GAME_TYPE_CUSTOM_SEED`; `state.cc` `game_state::game_is_normal`, `game_has_random_floors`; `initfile.cc`, files kept apart by type): borrowed: one list of types, with questions asked of it by name. Rejected: calling a seeded game "normal" for most of them.
- **Brogue CE** (`RogueMain.c`, `initializeRogue`; `rogue.playbackMode`): a typed seed is a run like any other and goes in the same scores. Rejected: ours carries things between runs and theirs does not, so there a number gives nothing to farm.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; wiki "Don't Starve Together", "Dedicated Server"): the mode belongs to the world and whoever joins takes it as it is. Borrowed: the host says it, the guest does not argue.

## Risks / Trade-offs

- **A new thing won between runs that nobody gates.** The main test plays each kind to its end on a full profile and compares every field of `Perfil.FIELDS`, so a new field fails until somebody writes down where it goes.
- **A veteran's daily is harder than their normal trip:** level 0, nothing brought. That is the point. A daily counts, so its summary still measures its mile against their best, as after a normal run.
- **What people already said** changes the words two players of one daily hear. Accepted in D2.
- **A guest who drops and comes back as a new body** loses practice and oficio from the log in any run today (`d2-run-kind.md`, "Dropped and back"). Not touched.
