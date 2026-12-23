## Context

Read in the code at `b9f671852` and in public pages on 2026-12-23. What was found, with links, dates and what nobody could check, is in the project files: `v2-specs/steam/facts/two-computers.md`. The rule was tried in made-up models, `v2-specs/steam/model/`, 1,000 histories a line, and on the game's own classes (TRIAL).

- **What the profile is.** One `ConfigFile`, `user://perfil.cfg`, read before the title and saved many times in a run. `SafeConfig` keeps it whole; `PerfilMerge` joins what two windows on one computer changed, by what each changed since it last read the file (`_base`). That base lives in memory and dies with the program, so two *computers* cannot be joined that way.
- **What Steam Cloud does.** [Valve](https://partner.steamgames.com/doc/features/cloud) (undated, read 2026-12-23) says that it copies files before and after each session; it joins nothing. Players' guides and one developer say the rest: when both sides changed, Steam's own window asks which to keep before the game opens (some report files replaced with no window), nothing older is kept, and after a dead battery or a Steam closed by force nothing goes up until the next time. What happens when only the game crashes nobody says.
- **Why the plan's rule was not enough.** `docs/v2/steam.md` kept beside the profile the last one this computer wrote and the one it started from. In the model that loses or doubles something in most histories: two evenings offline in a row and the first is gone; with another choice of base, runs count twice in 77 of 100 histories.

  | Rule | Two computers, 3 evenings in 10 offline | Three, 7 in 10 |
  | --- | --- | --- |
  | Nothing (one file over the other) | 30% of all runs lost | 64% |
  | A base, as the plan had it | 21% lost | 58% |
  | The greater of the two | 24% lost | 54% |
  | **What each computer gave (D3)** | **exact in all** | **exact in all** |

- **A folder carried by hand.** Our own FAQ tells players to copy the whole folder to the other computer, `settings.cfg` and its `player/id` included, and to delete that folder to start again. So nothing inside it can tell two computers apart, nor say that this one was here before.
- **No number of the machine does either.** `OS.get_unique_id()` on Windows is `GetCurrentHwProfileA`'s (`os_windows.cpp:2525`), which pages about different machines show with one same value, and Wine, which Proton is made of, gives everybody `{12340001-1234-1234-1234-123456789012}` ([`advapi.c`](https://github.com/ValveSoftware/wine/blob/proton_10.0/dlls/advapi32/advapi.c)).
- **A trip left halfway would be killed.** `lo-que-toca-hoy` (D11) closes at mile 0 a row under way that has no file. With the libreta on two computers, the laptop's honest trip comes to the desktop as exactly that.
- The player's id and secret are in `settings.cfg` (`PlayerIdentity`); `la-firma`, being built for v1, puts a key in the secret's place. Nothing of it is in the profile. Two computers of one person are two rafters for a host, and this change leaves it so.

## Goals / Non-Goals

**Goals:** nothing played is lost and nothing counts twice, from however many computers, in whatever order, whatever Steam's window was told; it is safe to join twice, or halfway, or never; one question a start at most, and only when two libretas do not know each other or one was thrown away here; a copy with no Steam that does not notice.

**Non-Goals:** the run left halfway (two copies of a live run is how a dead friend comes back); the settings (keys, screen and volume belong to a computer, and the player's key must not travel); carrying anything while the game is open; phones; Google's cloud, for which D1's class leaves room; a copy the player can go back to.

## Decisions

### Where it travels

- **D1. A box, and not the libreta.** `CloudBox` (`RefCounted`): `ready() -> bool` false, `account() -> String` "", `read() -> String` "", `write(text: String) -> bool` false. `SteamCloudBox` is the one of the copy with the tag `steam`. It keeps one file for each account, `libreta.cfg`, in Steam's Remote Storage, through `SteamLink`: `fileExists`, `getFileSize`, `fileRead(name, size)` (`ret` and `buf`), `fileWrite(name, bytes, size)`. It is ready when the link is and both of Steam's switches are on (`isCloudEnabledForAccount`, `isCloudEnabledForApp`): whoever turned the cloud off has said no, and nothing is read or written. More than 1 MB is not read. The shell holds one beside the logros' mirror, picked in the same way, and only in the game itself.

  The other way was Auto-Cloud: Steam is told the folder and the file's name, and needs no line of code. Rejected: it puts the other computer's file over `perfil.cfg` before the game opens, so whatever this computer had not sent has to be saved somewhere else first; it takes the libreta of whoever is signed in and gives it to whoever signs in next on the same Windows user; and it would do so before any question of ours. With the box, `perfil.cfg` is only ever written by the game.
- **D2. What goes in the box** is the libreta's own text (`Perfil`) without: `[viaje_ajeno]` (a friend's name and their run), `[tiendas]` (the lists of whose accounts), `[archivo]`, `run` in `[perfil]` and `who` in `[casas]` (each computer keeps its own). It ends in `[fin] whole=true`, and `LibretaShare.read` asks for that mark itself: `SafeConfig` only does when `[archivo]` is there. Nothing else leaves the computer: not `settings.cfg`, not a kept run, not the files beside them. A day's row does carry `who`, the short sum of the account it was begun with, or its result could go up under another's name. A full libreta (a hundred runs, 200 counts, the whole album) is 72 KB today; with what each computer gave, 79 KB for one and 101 for three. A box that cannot be read is left beside the profile (`libreta.cfg.rota`) and written over. One written by a newer version of the profile is left alone. What goes in is always made from the file, read again, and never from the object that a run holds, which does not know what a second window joined.

### What each computer gave

- **D3. `[casas]`.** `who`: the drawer this computer writes in. `drawers`: for each name, `n` and `sums`, what that computer has added to each count since it began to write it down, below zero too (points spent). `pasts`: totals from before anybody wrote it down. `marks`: when each choice last changed (D7). `saved`: the hour of the last save that changed anything, never earlier than the one it replaces. After every save of a v2 copy, the totals are what the drawers and the pasts come to (`Casas.held`, D9). So:
  - **Only one computer writes each drawer,** which is why the one with the greater `n` is always the newest and no base is needed.
  - **`Casas.settle(perfil)`, inside `Perfil.save`,** after two windows were joined: whatever the totals have moved goes in this computer's drawer and its `n` goes up by one. No event is followed. It also catches what a copy of v1 played on this computer, which carries the section untouched and moves the totals.
  - **The first time,** with no `[casas]` in the file: the totals **as they were read** are a past, and whatever this first save changes already goes in the drawer. (Taken as they are being saved, a boost bought in that moment is in the past of one computer and its price is not in the other's: 8 points and a boost of 4 where there were 8.) **A past keeps, beside its totals, a short sum of the run and the hour of each row that the log had** (six letters each). Two pasts with one of them in common are one past, for a folder was copied: it is kept under the smaller name with the sums of both. The oldest row alone would not do: from run 101 on it changes with every run. With no run ended there is no past, and what little there is goes in the drawer; otherwise every libreta begun in v2 would share one.
- **D4. A computer's name is written outside the game's folder:** `ThisComputer` (`game/scripts/run/this_computer.gd`) keeps `90 Millas/computadora.cfg` in `OS.get_cache_dir()` (on Windows `%LOCALAPPDATA%`; on Android the app's cache, which its backup leaves out, so a new phone is another computer). In it: `name`, eight letters by chance; `drawer`, the same eight, a dash and four more; `n`, the last page of that drawer that may have gone somewhere. It says nothing of who the player is.
  - **It goes on in that drawer when the libreta has it with at least that `n`.** Otherwise it begins another, its own eight letters and four new ones: the first time; in a folder that came from another computer; in an older copy put back; after the folder was deleted. So nobody ever writes a second version of a page that is already somewhere, and a folder that comes home unchanged goes on in its old drawer.
  - **`n` is written** when a drawer begins, before the box is, and as the game closes: always after the profile. With the file gone there is one drawer more and no harm. If it cannot be written, the libreta's own `who` goes on, as if nobody ever copied a folder.
  - Whoever deletes the folder to start again is therefore known: the box has a drawer with these eight letters and the libreta does not (D14).
  - In tests and in a bot the path is empty and nothing is written down; `check.py` already gives the game a folder of its own.
- **D5. What has a drawer:** `runs`, `landings`, `puntos`, the lifetime `counts` (all but `first_met_*`, which is a run's number), `carried_xp`, `boost_ranks`, and each thing bought for the raft (`raft_wares`), as a boost of one rank.

### The join

- **D6. `LibretaShare.join(here, box)`,** pure. The shell takes the file's turn once (`SafeConfig.hold`), reads with `Perfil._load` and saves with a `_save_held` that `save` gets inside: `load_from` and `save` each take the turn themselves, and taken twice it waits its 300 ms, goes on and lets go of somebody else's.

  | What | How |
  | --- | --- |
  | Drawers | the greater `n` of each name |
  | Pasts | one past, when they share a row's sum: of each count the greater, but points, ranks and things for the raft together from one of the two, the one with more runs or, with as many, the one whose points and purchases are worth more. Otherwise both |
  | Totals | what the drawers and the pasts come to (D9) |
  | The log | one row a run, by the log's `run` (the run's own name since `que-viaje-es`, its number in an older row). One that ended over one that was cut; of two cut, the later `at`, then the one with less XP paid; by the hour it ended; numbered again from `runs` down; a hundred |
  | Runs and landings of the past | no fewer than the two logs together show, before they are cut to a hundred |
  | `best_island`, `best_mile`, `first_met_*` | the greater |
  | `[reparto]` (`quien-es-el-ultimo`) | `trips` the greater; each thing by how long ago it came out, the less of the two, counted back from the joined `trips`; `numbers` moved in the same way, the newest eight, and that of a run kept on this computer always among them |
  | `won` | either |
  | Album, places, keepsakes, recipes, plants, looks, endings, logros won | all of both |
  | Lines read and heard | all of both, those of the side with the later `saved` at the end |
  | `unseen`, `logros_new`, `logros_found` | a mark stays if both have it, or if the other side does not have the thing yet |
  | The day's trips | D8 |
  | The choices | D7 |
  | `saved` | the later |

  It gives the same whichever side is "here", it may be done any number of times, and halfway: a join that dies before its save is done again at the next start. Every name in `Perfil.FIELDS` has a rule in one table, and a test fails for one that has none. Of what it reads, `la-lata`, `quien-es-el-ultimo`, `la-cola-de-hoy` and `lo-que-toca-al-grupo` may not be built yet: whichever comes last adds its row.
- **D7. Choices go by groups, each with the hour it last changed and a short sum of what it was then.** The last line in its two languages; the cross with its four fields; the raft's name and what flies; the keepsakes that go along; the goal and its run; the Experiencia level; the tin. `save` writes the hour of a group that **this** computer changed since it last read or joined; one that a join brought keeps the hour it came with, or an old choice would turn into the newest without anybody choosing. When a value read is not the one its sum says, a copy that knows nothing of this changed it, and it gets the hour of that reading. The hour is this computer's, or one more than the hour it replaces when that is later: a clock that once was in 2035 does not win for ever. The later one stands, whole; with two hours alike, the greater sum, so that both sides choose the same. So a thing taken out of the tin on the laptop does not come back with the desktop's copy.
- **D8. The day's trips.** Each row says when it began (`began`, which `lo-que-toca-hoy` writes from its first day) and gets `house`, the eight letters of the computer it was begun on; a row without one gets this computer's the first time.
  - **One trip in two rows** (one `id`; the lone player's or a party's): state, count and sittings of the one further along, and with two ended the lower count, for a trip that was copied never pays; a party's, closed with no result, is the least far along of all; `sent` the one further along too (nothing, the 0, settled without going, gone); `who` the one that is not empty; `apart` 2 (joined halfway) only if both say it, since whoever began it on either computer began it.
  - **Two trips of one date,** which takes two computers that had not talked. A result that is in a store's table stands, for the table will not give it up: the row whose own went (`la-cola-de-hoy`, D4), or one made from the table's answer (`id` 0, D6 there). Then ended beats under way, a party's day closed with no result the least of all. Then, of two ended, the one that began first, which is the rule of "One try counts". Of two under way each computer keeps its own row and its file until one ends, and the box has the one that began first.
  - A trip kept here whose date has another's result goes on as one repeated ("Again, for the love of it"): nobody loses the island they were on.
  - **A row is another computer's when its `house` is not this one's and no file with its `id` is here.** With the file here (the folder was carried by hand) it is gone on with, and the row takes this computer's `house`.
  - **`close_lost` closes only this computer's rows**, the lone player's at mile 0 and the party's with no result. Another computer's stays under way, spends the day here, and the page says «Lo empezaste en otra computadora: allá lo sigues.»; the month, «A medias, en tu otra computadora.» One of another day does not stand above the page, and starting today's asks nothing about it and closes nothing. A party's says what it already says, that it stayed at the host's place, which is so even when the host is oneself. If the store's table turns out to hold a result for a day that is under way on another computer, the day is ended here with it as soon as the page has the answer.
- **D9. Points and what they buy are one sum,** worked out and not corrected. `held`: the ranks of a boost are the sum of its ranks, no more than its top and no fewer than none; the points are the sum of the points and the price of every rank over the top, less that of every rank below none. So a boost bought on both computers is there once and its points are back, one sold on both gives its points once, and it comes out the same in any order. A thing for the raft is a boost of one rank. What is still below zero, points spent twice on two different things, is forgiven where the join finds it: the difference goes in a past of its own, `fiado`, which counts once if two computers forgive the same.
- **D10. Points are not cut by a join.** Over the bank's limit nothing more goes in until some are spent, which is what the game does today.
- **D11. What the joined counts earn** comes when the game next looks: logros at the title, right after (`los-logros`, D3), keepsakes at the next run's end. **A run left halfway here remembers the XP its player set out with** (`RunSave.about`), and `Herencia.keep` counts what it taught from there. Today it counts from what the profile carries when the run ends, and a join in the middle would eat it. A file without that row counts as today.

### When, and what is asked

- **D12. Three moments.** Read and joined once a start, in `GameShell._ready`, before the first title, and again after an answer. Written, after `perfil.cfg` and never before it: when the join is done, when a run's end has been saved, and as the game closes. Written only when the box would not already say the same (`LibretaShare.same`, which knows which lists have an order and passes over `saved`): a game opened and closed changes nothing, or Steam's window would come up for nothing.
- **D13. Whose it is** comes from `logros-en-steam` (D5): the libreta is shared with the accounts in `store_accounts` and never with one in `store_refused`. The first account is taken without a word, unless the two libretas do not know each other. While a question stands with no answer the box is not read into the libreta nor written, and what waits to go to the store waits too: logros from before, and the day's results.
- **D14. When to ask.** Read from the top; the first row that fits decides:

  | In the box | Here | |
  | --- | --- | --- |
  | nothing | a run ended | written |
  | nothing | no run ended | nothing is written: an empty libreta on Steam only gives its window something to ask about |
  | a drawer or a past that the libreta here has | | joined |
  | no run ended | | joined |
  | a drawer with this computer's eight letters | | the libreta was here and is gone: "Traerla" or "Empezar de cero" |
  | runs | no run ended | joined: a new computer gets everything without a word |
  | runs | runs | never met: "Juntarlas" or "Dejarlas aparte" |

  "Traerla" joins and keeps whatever was played since; "Empezar de cero" writes the libreta that is here over the box. "Son míos" to the account's question also joins, with no second one, and its words say so. "Dejarlas aparte" is the same as "No son míos": the account goes to `store_refused`. Before anything that an answer joins or writes over, both libretas are left beside the profile (`perfil.cfg.antes`, `libreta.cfg.antes`), for whoever writes to us in tears. "Cancelar" and Esc ask again at the next start.
- **D15. Where the focus is.** `ConfirmBox` with its three buttons; `offer_other` puts it on the last. On "Traerla", which loses nothing. On "Dejarlas aparte": joining two people's libretas cannot be undone, and staying apart can, in Ajustes. All by the rules of the account's question (`logros-en-steam`, D6): over the menu, deaf for its first 0.8 s, never on a first launch before the name is given. That one matters here: whoever deleted the folder meets the window of the name first, and the question when it closes.
- **D16. The box in Ajustes.** «Lo guardado aquí es de mi cuenta de Steam», in the Steam copy while the account is known, and only in the Ajustes opened from the title: in a run's, `hide_name()` hides it with the other rows that are fixed. On is `store_accounts`, off is anything else. The screen only says that it was pressed; the shell reads the profile afresh, moves the account from one list to the other and saves. Turned on, going back to the title reads the box, joins, or asks what there is to ask, even if this start has asked already: the player came for it. Turned off, nothing that was joined comes apart. The list of settings has room for one row more (looked at, 288 px of 360).
- **D17. The news.** When a join brings runs, the goal's plate on the title says how many came through Steam, once, until the title is left. It names the road and not the computer: they may be this one's own, from before Windows was set up again. No window, no sound.
- **D18. The word.** In the game's menus "Libreta" is the notebook of the run one is playing. What stays between runs is on "Recuerdos", and its list of runs is headed «Bitácora» / "Logbook". So these questions speak of the *bitácora*, and "libreta" stays in the change's name and in our papers.

### Steam's side

- **D19. On Steam's site, by hand:** a quota of 1 MB and 10 files for each player (Valve gives no number to use; ours is ten times a full libreta of three computers), no Auto-Cloud path, and **Dynamic Cloud Sync off**: with it on, Steam may change the box under a game that was put to sleep and expects the game to notice. The same in the game and in the free test app, each with its own number, and **saved and published** each time, or `fileWrite` answers no and nobody is told. The switch that gives the cloud only to developers stays on until the by-hand list is done; taking it off is published too, and then the box is looked at with an ordinary account.

## References

- **Google's guide to Android's old cloud save** ([in Android's repository, 2013-06-20](https://android.googlesource.com/platform/frameworks/base/+/9c309d3%5E%21/)): why the greater of two totals loses, why a total and a difference count twice, and a drawer for each installation. Borrowed: the drawer. Rejected: folding away one that has been still for months, because its computer may come back.
- **Shattered Pixel Dungeon** (`Badges.loadGlobal`, `Rankings.load`; `ui/changelist/v0_3_X_Changes.java`): badges once travelled through Google's service, and the code that joined them is not in the open source we have. The runs and the settings stay. Borrowed: that what a player has *won* travels and a run does not.
- **Brogue CE** (`platformdependent.c`, `saveHighScore`): a list in this computer's folder and nothing else. Nothing to take.
- **DCSS** (`hiscores.cc`, `hiscores_read_to_memory`): one line for each game, added at the end and never changed, and totals worked out from them. Borrowed: a log can be put together where a total cannot, so the log mends the runs of the past (D6).
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Crossplay and platform accounts"): what a player wins lives with the account on the maker's server, and a world with its host. Rejected: the server. Borrowed: that a world is never in two places.

## Risks / Trade-offs

- **[What the public pages do not say]** Whether a write with no connection goes up later, what the window compares, what happens after a crash and after sleep. The rule needs none of it: the libreta here is whole whatever happens. The by-hand list looks at each.
- **[This computer's file picked in Steam's window, and the other computer gone]** What only the cloud had is lost: a laptop that was sold gave its runs there and nowhere else. The cloud's file is always the safe one to pick, because what this computer has is in `perfil.cfg`, whole. The FAQ says so.
- **[A file lost while Steam threw the other away]** What had not gone up is gone. In the model, with files deleted all the time, 75 to 89 of 100 histories were still exact and none counted twice.
- **[v1 played on two computers after copying the folder]** Runs and landings come out right (the log knows them) in 983 to 1,000 of 1,000 histories; the other counts of those runs keep the greater of the two, and so do the runs with more than a hundred of them.
- **[The file outside the folder emptied by a cleaning program]** One drawer more each time. A drawer holds only what was added while it was in use, under a kilobyte for an evening.
- **[Somebody else's run counted twice]** A guest cut off on the laptop who goes back in from the desktop is another rafter for the host, and the libreta says two runs for one. The log has it once.
- **[One tin]** Two things left on two computers that had not talked: one is lost, the earlier. The same thing may come out on both.
- **[A second try with both computers offline]** It cannot be stopped. With no result in the table the one that began first stands. Where there is a table, the first one that gets to it does, and the libreta follows it, so that the page and the friends' line never say two things. And one that ends while the first is still under way stands: the first goes on, for the love of it.
- **[Starting over]** takes starting over on each computer: one that still has the old libreta brings it back. The FAQ says so.
- **[Two people, one libreta]** A brother's trip of the day spends the day in the libreta of whoever's computer it is, as in a copy with no store.
- **[A clock that is wrong]** can make an older choice stand, and never touches a count.
