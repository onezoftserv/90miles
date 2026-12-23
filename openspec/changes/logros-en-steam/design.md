## Context

- `los-logros` keeps the ids won in the profile, in order, and finds what is new at three moments (its D3). Nothing in it names a store.
- `la-cola-de-hoy` (D1) has the pattern for something a store may answer: a class whose own methods do nothing, a subclass for each store, held by the shell, picked by the copy's feature tag, polled. "Tests, bots and recordings SHALL reach no store" is there too.
- `la-copia-de-steam` starts Steam, runs its callbacks and says whether it is there and whose account it is.
- What Steam asks, with sources and dates, is in the project files (`v2-specs/logros/facts/steam.md`). The names below are those of GodotSteam 4.24. In short: `getAchievement(name)` gives whether it exists and whether it is won; `setAchievement(name)` only marks it in memory and may be repeated; `storeStats()` sends it and makes the pop-up, and may be refused if called more than about once a minute; what was marked and not sent goes up when the program ends; offline, with Steam open, Steam keeps it and sends it later. `requestCurrentStats` no longer exists in the add-on.

## Goals / Non-Goals

**Goals:** everything won is on Steam sooner or later, whatever the order of playing, buying and connecting; nobody gets somebody else's past without being asked; one place where a name is written.

**Non-Goals:** bars of progress and pop-ups of progress (players call them spam, and each needs a counter on Steam of its own); reading Steam's list into the profile; Google Play (nothing in v2; the class leaves room); anything that Steam's list opens in the game.

## Decisions

- **D1. `LogroMirror`** (`RefCounted`): `ready() -> bool` false, `account() -> String` "", `has(id) -> bool` false, `give(ids: Array[StringName]) -> void` nothing, `poll(delta) -> void` nothing. `SteamLogros` is the subclass for the copy with the tag `steam`. The shell holds one beside the score table, picked in the same way, and only in the game itself: a shell that a test, a bot or a recording runs keeps the base one.
- **D2. It compares, it does not queue.** `Logros.missing(perfil, mirror)` is every id won, with a file in this copy, that the mirror does not have. It is asked (a) when the mirror becomes ready, which may be some frames after the title shows, (b) after each of the three saves of `los-logros` D3. So a start with Steam closed, a refused `storeStats` and a crash all mend themselves at the next start, and no list of "sent" exists to be wrong.
- **D3. `SteamLogros.give`** marks each with `setAchievement` and calls `storeStats` once. If that says no, or `user_stats_stored` comes back with anything but 1, it is tried again after two minutes, and once more when the game closes. A name that Steam does not know (`ret` false: not published yet, or the test copy of the game, which has a number of its own) is written once in the log and left. It never calls `clearAchievement` nor `resetAllStats`.
- **D4. All at once for the past.** The first time, up to 20 may pop up in a few seconds over the title. The other way, to mark them and let Steam send them when the game closes, would be quiet, but it stands on two sentences of the documentation that nobody we read has put together. No complaint was found about old ones arriving at once; there are many about old ones that never arrive. By-hand case 2 looks at it, and if it is ugly the quiet way is one line.
- **D5. Whose they are.** The profile gets a section `[tiendas]` with two lists, `store_accounts` (theirs) and `store_refused` (not theirs). Each entry is the store and a short sum of the account, `steam:` and the first 12 letters of the SHA-256 of its number, because a player may send us their profile with a fault, and it should not say by itself who they are. The first account that comes is written in the first list without a word: a profile that no store has seen belongs to whoever sits there, and in nearly every house that is right. The same account: nothing to ask. **Another one is asked once.** "Son míos" puts it in the first list. "No son míos" puts it in the second, and from then on that account is given only what is won while it is in: the ids that the check of that moment found new, and no comparison. Esc or "Cancelar" asks again at the next start.
- **D6. The question stands on the title**, never in a run, in a lobby or over the questions of a first launch; it waits its turn after "a run is waiting" and before nothing. It is `ConfirmBox`, as the title's other questions, with its three buttons (`offer_other`): "Cancelar", "Son míos", and the focus on "No son míos": a mistake there costs less than giving a brother forty hours of somebody else.
- **D7. One tool for the store's page.** `tools/build/steam_logros.py` reads `resources/logros/*.tres` and writes in `build/steam/logros/` the list (`api_name`, `spoiler` 1 for the ones with a hint), the words (`name` and `description` in `english`, `spanish`, `latam`, the two Spanish ones alike) and a picture of 256×256 for each: its cell of 64×64 in the larger of the two sheets, each pixel four times as wide (`docs/v2/art/los-logros.md`). Steamworks makes the grey one. The columns are those of Valve's open page on 2026-10-26: read it again before the first upload. The name on Steam is our id, which never changes; `test_content_validator.gd` holds it to small letters, digits and `_`.
- **D8. What the store shows before it is won.** The seven with a hint are "spoiler" there: Steam hides their name and text until they are won or asked for. The ones that wait for another are plain: Steam has no such thing, and "Llega diez veces" spoils nothing.

## References

- **Shattered Pixel Dungeon** (`services/updates/UpdateService.java`; `Badges.saveGlobal`): what a store can do stands behind one class that answers "supported or not", and the list is the game's own file. Borrowed, both. No copy of its badges to a store was found in its open code.
- **Brogue CE** (`platform.h`, `notifyEvent`): the platform is told, and may ignore it. Borrowed: the game goes on without an answer.
- **DCSS:** has no such list; its milestones go to its own servers. Nothing to take.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Crossplay and platform accounts"): what a player wins is tied to the store's account and lives on its server. Rejected: ours lives on the player's computer and the store has a copy.

## Risks / Trade-offs

- **The names are published by hand** in Steamworks after the tool writes them. A logro added in a release and forgotten there is given at the first start after it is published.
- **The date on Steam** is the day it arrived there and not the day it was won.
- **A "no" pressed by mistake** is kept for that account. The player loses only the past, and only on Steam.
- **Until the game has sold enough**, Valve does not count its logros in a player's totals and gives no number for "enough". No text of ours promises it.
- **In the first weeks, Steam's pop-up and our summary say the same thing twice.** It is Steam's custom, and the player can turn it off there.
