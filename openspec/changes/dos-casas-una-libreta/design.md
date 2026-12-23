## Context

Read in the code at `b9f671852` and in public pages on 2026-12-23. What was found, with links, dates and what nobody could check, is in the project files: `v2-specs/steam/facts/two-computers.md`. The rule was tried in two made-up models, `v2-specs/steam/model/` (`dos_casas.py`, `choices.py`), 1,000 histories a line.

- **What the profile is.** One `ConfigFile`, `user://perfil.cfg`, read before the title and saved many times in a run. `SafeConfig` keeps it whole; `PerfilMerge` joins what two windows on one computer changed, by what each changed since it last read the file (`_base`). That base lives in memory and dies with the program, so two *computers* cannot be joined that way.
- **What Steam Cloud does** ([Valve](https://partner.steamgames.com/doc/features/cloud), undated, read 2026-12-23): it copies files before and after each session and joins nothing. When both sides changed, its own window asks which to keep, before the game opens; players report files replaced with no window at all. It keeps no older version that anybody can go back to. After a crash or a dead battery nothing goes up until the next time.
- **Why the plan's rule was not enough.** `docs/v2/steam.md` kept beside the profile the last one this computer wrote and the one it started from. In the model that loses or doubles something in most histories: two evenings offline in a row and the first is gone; with another choice of base, runs count twice in 77 of 100 histories.

  | Rule | Two computers, 3 evenings in 10 offline | Three, 7 in 10 |
  | --- | --- | --- |
  | Nothing (one file over the other) | 30% of all runs lost | 64% |
  | A base, as the plan had it | 21% lost | 58% |
  | The greater of the two | 24% lost | 54% |
  | **What each computer gave (D3)** | **exact in all** | **exact in all** |

- **A folder carried by hand.** Our own FAQ tells players to copy the whole folder to the other computer, `settings.cfg` and its `player/id` included. So the id alone does not tell two computers apart.
- **A trip left halfway would be killed.** `lo-que-toca-hoy` (D11) closes at mile 0 a row under way that has no file. With the libreta on two computers, the laptop's honest trip comes to the desktop as exactly that.
- `la-firma` (v1) keeps the player's key in `settings.cfg` and writes nothing in the profile. Two computers of one person are two rafters for a host, and this change leaves it so.

## Goals / Non-Goals

**Goals:** nothing played is lost and nothing counts twice, from however many computers, in whatever order, whatever Steam's window was told; it is safe to join twice, or halfway, or never; one question at most, and only when two libretas do not know each other; a copy with no Steam that does not notice.

**Non-Goals:** the run left halfway (two copies of a live run is how a dead friend comes back); the settings (keys, screen and volume belong to a computer, and the player's key must not travel); carrying anything while the game is open; phones; Google's cloud, for which D1's class leaves room; a copy the player can go back to.

## Decisions

### Where it travels

- **D1. A box, and not the libreta.** `CloudBox` (`RefCounted`): `ready() -> bool` false, `account() -> String` "", `read() -> String` "", `write(text: String) -> bool` false. `SteamCloudBox` is the one of the copy with the tag `steam`. It keeps one file for each account, `libreta.cfg`, in Steam's Remote Storage, through `SteamLink`: `fileExists`, `getFileSize`, `fileRead(name, size)` (`ret` and `buf`), `fileWrite(name, bytes, size)`. It is ready when the link is and both of Steam's switches are on (`isCloudEnabledForAccount`, `isCloudEnabledForApp`): whoever turned the cloud off has said no, and nothing is read or written. More than 1 MB is not read. The shell holds one beside the logros' mirror, picked in the same way, and only in the game itself.

  The other way was Auto-Cloud: Steam is told the folder and the file's name, and needs no line of code. Rejected: it puts the other computer's file over `perfil.cfg` before the game opens, so whatever this computer had not sent has to be saved somewhere else first; it takes the libreta of whoever is signed in and gives it to whoever signs in next on the same Windows user; and it would do so before any question of ours. With the box, `perfil.cfg` is only ever written by the game.
- **D2. What goes in the box** is the libreta's own text (`Perfil`), with the marks of a whole file, without: `[viaje_ajeno]` (a friend's name and their run), `[tiendas]` (whose accounts), `[archivo]`, and `run` in `[perfil]`. Nothing else leaves the computer: not `settings.cfg`, not a kept run, not the files beside them. About 75 KB full in v1's shape, and 145 with all of v2 and three computers; worked out, not weighed. A box cut short is written over at the next chance. One written by a newer version of the profile is left alone.

### What each computer gave

- **D3. `[casas]`.** `who`: this computer's name in the libreta. `drawers`: for each name, `n` and `sums`, what that computer has added to each count since it began to write it down, below zero too (points spent). `pasts`: totals from before anybody wrote it down. `marks`: when each choice last changed (D7). After every save of a v2 copy, each total is the sum of the drawers and the pasts. So:
  - **Only one computer writes each drawer,** which is why the one with the greater `n` is always the newest and no base is needed.
  - **`Casas.settle(perfil)`, inside `Perfil.save`,** after two windows were joined: whatever the totals have moved goes in this computer's drawer and its `n` goes up by one. No event is followed. It also catches what a copy of v1 played on this computer, which carries the section untouched and moves the totals.
  - **The first time,** with no `[casas]` in the file: the totals are a past, kept under a short sum of the oldest row of the log, and the drawer starts empty. A folder that was copied by hand has the same oldest row on both computers, so its past is known to be one past.
- **D4. A computer's name** is eight letters of the SHA-256 of the player's id and `OS.get_unique_id()`, a dash and four letters by chance. The first eight tell the computer, folder copied or not; the four are new for each libreta that begins here. When the eight in `who` are not this computer's (a folder carried by hand), a new name is taken and the old drawer stays as it is, for its computer will bring a newer one. The shell gives the name at the start (`settings.identity.id`, never the stand-in of a disk that is full). In tests and in a bot it is empty and nothing is written down. On a phone the player's id alone: nobody copies that folder, and a machine's number is something a store asks about. What the number is inside Proton is not known; if it changes, there is one drawer more and no harm.
- **D5. What has a drawer:** `runs`, `landings`, `puntos`, the lifetime `counts` (all but `first_met_*`, which is a run's number), `carried_xp`, `boost_ranks`.

### The join

- **D6. `LibretaShare.join(here, box)`,** pure, under the file's turn (`SafeConfig.hold`) from the reading to the saving:

  | What | How |
  | --- | --- |
  | Drawers | the greater `n` of each name |
  | Pasts | each by its name; of one in both, the greater of each count |
  | Totals | drawers and pasts, summed. A count below zero reads as none |
  | The log | one row a run, by `run_id` and, without one, by `run`; a run that ended over one that was cut; by the hour it ended; numbered again from `runs` down; a hundred |
  | Runs and landings of the past | no fewer than the joined log shows, while it has under a hundred rows |
  | `best_island`, `best_mile`, `first_met_*`, `[reparto]` | the greater |
  | `won` | either |
  | Album, places, keepsakes, recipes, plants, looks, endings, what was bought for the raft, logros won | all of both |
  | Lines read and heard | all of both, those of the side saved last at the end |
  | `unseen`, `logros_new`, `logros_found` | a mark stays if both have it, or if the other side does not have the thing yet |
  | The day's trips | D8 |
  | The choices | D7 |

  It gives the same whichever side is "here", it may be done any number of times, and halfway: a join that dies before its save is done again at the next start. Every name in `Perfil.FIELDS` has a rule in one table, and a test fails for one that has none.
- **D7. Choices go by groups, each with the hour it last changed.** The last line in its two languages; the cross with its four fields; the raft's name and what flies; the keepsakes that go along; the goal and its run; the Experiencia level; the tin. `save` writes the hour of a group that differs from what was read. The hour is this computer's, or one more than the hour it replaces when that is later: a clock that once was in 2035 does not win for ever. The later one stands, whole; two without an hour, the side saved last. So a thing taken out of the tin on the laptop does not come back with the desktop's copy.
- **D8. The day's trips.** Each row says when it ended (`at`, which `lo-que-toca-hoy` writes from its first day) and gets `house`, the eight letters of the computer that began it; a row without one gets this computer's the first time. One trip in two rows: the one further along. Two trips of one date, which takes two computers that had not talked: ended beats under way; of two ended, **the one that ended first**, so that a second try never pays; one made from a table's answer (`la-cola-de-hoy`, D6) gives way to the trip's own. Of two under way each computer keeps its own row and its file until one ends, and the box has the one with more sittings, then the smaller name. When another computer's has ended, the file here goes, as the rule of "one try counts" already says.

  A row under way of **another computer** is never closed here at mile 0, spends the day here, and the page says «Lo empezaste en otra computadora: allá lo sigues.» The month shows it as any other under way. In a party's rows nothing changes: what is closed here with no result opens again by its own name.
- **D9. A boost bought on both** comes out over its top rank. The ranks too many go out of this computer's drawer and their points come back in it. If both computers do it before talking again, the boost is at none and its points are all back: it can be bought again.
- **D10. Points are not cut by a join.** Over the bank's limit nothing more goes in until some are spent, which is what the game does today.
- **D11. What the joined counts earn** comes when the game next looks: logros at the title, right after (`los-logros`, D3), keepsakes at the next run's end.

### When, and what is asked

- **D12. Three moments.** Read and joined once a start, in `GameShell._ready`, before the first title. Written, after `perfil.cfg` and never before it: when the join is done, when a run's end has been saved, and as the game closes. Written only when the box would not already say the same (`LibretaShare.same`, which knows which lists have an order): a game opened and closed changes nothing, or Steam's window would come up for nothing.
- **D13. Whose it is** comes from `logros-en-steam` (D5): the libreta is shared with the accounts in `store_accounts` and never with one in `store_refused`. The first account is taken without a word, unless the two libretas do not know each other. While a question stands with no answer the box is not read into the libreta nor written.
- **D14. When to ask.** At most one question a start, on the title, in the place and by the rules of the account's:

  | Here | In the box | |
  | --- | --- | --- |
  | anything | nothing | written |
  | they share a drawer or a past | | joined |
  | no run ended | runs, none of them this computer's | joined: a new computer gets everything without a word |
  | no run ended | a drawer of this computer | the libreta was here and is gone: "Traerla" or "Empezar de cero" |
  | runs | runs, and they share nothing | "Juntarlas" or "Dejarlas aparte" |
  | runs | no run | joined |

  "Son míos" to the account's question also joins, with no second one. "Dejarlas aparte" is the same as "No son míos": the account goes to `store_refused`. "Empezar de cero" writes the empty libreta over the box and leaves what was in it beside the profile, as `perfil.cfg.antes`, for whoever writes to us in tears. "Cancelar" and Esc ask again at the next start.
- **D15. Where the focus is.** `ConfirmBox` with its three buttons (`offer_other`). On "Traerla", which loses nothing. On "Dejarlas aparte": joining two people's libretas cannot be undone, and staying apart can, in Ajustes.
- **D16. The box in Ajustes.** «Esta libreta es de mi cuenta de Steam», in the Steam copy while the account is known. On is `store_accounts`, off is `store_refused`; with no answer yet it is off. Turned on, going back to the title asks what there is to ask, or joins. Turned off, nothing that was joined comes apart. The list of settings has room for one row more (looked at, 288 px of 360).
- **D17. The news.** When a join brings runs, the goal's plate on the title says how many, once, until the title is left. No window, no sound.

### Steam's side

- **D18. On Steam's site, by hand:** a quota of 1 MB and 10 files for each player (Valve gives no number to use; ours is six times the full size), the switch that gives the cloud only to developers until the by-hand list is done, no Auto-Cloud path, and **Dynamic Cloud Sync off**: with it on, Steam may change the box under a game that was put to sleep and expects the game to notice.

## References

- **Google's guide to Android's old cloud save** ([in Android's repository, 2013-06-20](https://android.googlesource.com/platform/frameworks/base/+/9c309d3%5E%21/)): why the greater of two totals loses, why a total and a difference count twice, and a drawer for each installation. Borrowed: the drawer. Rejected: folding away one that has been still for months, because its computer may come back.
- **Shattered Pixel Dungeon** (`Badges.loadGlobal`, `Rankings.load`; `ui/changelist/v0_3_X_Changes.java`): badges once travelled through Google's service, and the code that joined them is not in the open source we have. The runs and the settings stay. Borrowed: that what a player has *won* travels and a run does not.
- **Brogue CE** (`platformdependent.c`, `saveHighScore`): a list in this computer's folder and nothing else. Nothing to take.
- **DCSS** (`hiscores.cc`, `hiscores_read_to_memory`): one line for each game, added at the end and never changed, and totals worked out from them. Borrowed: a log can be put together where a total cannot, so the log mends the runs of the past (D6).
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Crossplay and platform accounts"): what a player wins lives with the account on the maker's server, and a world with its host. Rejected: the server. Borrowed: that a world is never in two places.

## Risks / Trade-offs

- **[What the public pages do not say]** Whether a write with no connection goes up later, what the window compares, what happens after a crash and after sleep. The rule needs none of it: the libreta here is whole whatever happens. The by-hand list looks at each.
- **[A file lost while Steam threw the other away]** What had not gone up is gone. In the model, with files deleted all the time, 75 to 89 of 100 histories were still exact and none counted twice.
- **[v1 played on two computers after copying the folder]** Runs and landings come out right (the log knows them) in 983 to 1,000 of 1,000 histories; the other counts of those runs keep the greater of the two. With more than a hundred runs before v2, the runs too.
- **[Somebody else's run counted twice]** A guest cut off on the laptop who goes back in from the desktop is another rafter for the host, and the libreta says two runs for one. The log has it once.
- **[One tin]** Two things left on two computers that had not talked: one is lost, the earlier. The same thing may come out on both.
- **[A second try with both computers offline]** It cannot be stopped, only not paid.
- **[Starting over]** takes starting over on each computer: one that still has the old libreta brings it back. The FAQ says so.
- **[A clock that is wrong]** can make an older choice stand, and never touches a count.
