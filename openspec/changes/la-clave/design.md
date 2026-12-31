## Context

Read in the code at `5f42786b` (screens: `v2-specs/facts/d4-screens.md` in the project files).

- A run's number is `GameShell._roll_seed()`: 32 bits and never 0. `la-serie` says which deal a number means; `que-viaje-es` gives the kind and the door (`next_run`).
- Alone: title, oficio window, run. With friends: the host's lobby opens **after** the number is chosen and island 1 is built.
- `_rematch()` already makes a new lobby on the same connection and takes every client with it.
- The join screen already takes a whole pasted message and keeps the part it needs (`JoinScreen.paste`). Letters for a gamepad: `PadKeyboard.serve(field, Kind.NAME, …)`.
- The secret's pieces are laid by one call, `SecretRun.piece_at`, in `SandbarIsland.furnish`; the cay itself needs both pieces in somebody's bag.

## Goals / Non-Goals

**Goals:** a trip that can be said over the phone; no way to open the wrong trip without seeing it; nothing to farm.

**Non-Goals:** the daily's words and the refusal of days to come (`lo-que-toca-hoy`); the challenges in the message; a list of old claves (Recuerdos has no row left: a run's number is in its log for later).

## Decisions

- **D1. 256 words, four of them.** `Clave.words_of(number)`: the four bytes, the highest first, each a place in the list. Every number has one name and every name one number, so nothing is stored and nothing can clash. The name that would be 0 (`abanico` four times) opens 1. The list and its order never change; a test holds its hash.
- **D2. One list for both languages.** They are names. A Cuban in Tampa and a Pole in Kraków can read them to each other, badly, and the slip is caught (D4).
- **D3. How a text is read** (`Clave.read(text, daily: Callable = Callable()) -> Dictionary` with `state`, `number`, `word`, `guess`, `series`). Lower case; then á à â ä ã å are a, é è ê ë are e, í ì î ï are i, ó ò ô ö õ are o, ú ù û ü are u, ñ is n and ç is c, and a loose accent (U+0300 to U+036F) goes; after that everything that is not a-z or 0-9 is a space, several spaces are one, and there is none at the ends. This rule never changes, or every phrase anybody shared would open another trip. A text in other letters (Cyrillic) leaves nothing, and is "nothing". Then, in this order:
  1. four words of the list in a row, anywhere: a **clave**. A number after `serie` or `series` is the message's series.
  2. exactly four words, three of them in the list: a **slip**. It names the fourth and, when one word of the list is a letter away, asks if it is that one. (No two words of the list are one letter apart. 69 pairs are two apart, so it can happen that two are as near: then it guesses none.)
  3. any letter or digit left: a **phrase**. Its number is the first 8 hexadecimal digits of SHA-256 over `clave|<text as read>`, and 0 becomes 1.
  4. nothing.
- **D4. The window says it before the player presses.** The line under the field changes as they write, and "Usar" is off for a slip and for nothing. A phrase with two wrong words of a clave would open some other trip; the line then reads "De esa frase sale un viaje" and not "Clave completa", which is the difference to see. A slip is not opened even at a second press: somebody who reads four words over the phone and hears one wrong would play the wrong trip and argue about it for a week. Whoever really wants those four words as a phrase adds a fifth.
- **D5. The message is one line.** `LineEdit` drops line breaks when something is pasted, and words on two lines would stick together. None of the message's own words may be in the list; a test checks both languages.
- **D6. Where it is.** Alone, a small button in the oficio window: the window then stays open with the words at the top and the player picks an oficio as always. With friends, a button in the host's lobby. There is no "new trip" page to put it on, and a new one would be one more press for everybody who never uses a clave. The clave window itself only answers with a number; whoever opened it knows what to do with it.
- **D7. The lobby is made again** through `_rematch()`, with `next_run` set: the old run goes, the clients are called, the new lobby opens. One path, already tested, instead of a second way of changing the number under people who are in it. In a lobby nobody has a body yet, so `look_slots()`, which `_rematch()` hands over today, is empty there. The host keeps the seats already (`cual-es-cual`, v1): in `session.carried_looks` while the lobby is open (`CoopSession._keep_seat`), and by player in `session.looks_away`, which `_rematch()` already hands over and the new lobby reads, so everybody sits where they did in whatever order their requests come. From a lobby `_rematch()` hands over `carried_looks` in place of `look_slots()`, for the host's own, and nothing more is needed. (`el-oficio-que-te-toque` deals by the order of these seats.) The host's call to the clients says whether it comes from a run (`RunRematch.begin(again: bool)`): from a run or its summary everybody's lobby says «Otro viaje con el mismo grupo.», as today; from a lobby `_rematch_lobby` stays as it was, on the host and on every client. The trip's line has a label of its own, and while it shows the rematch line is hidden, except the line of a kept trip («Sigue el viaje: isla 3, día 4.» and who is missing), which stays under it. The host's button hides in a kept trip's lobby. `CoopSession.receive_trip(kind, date, number)` tells those in the lobby which trip it is, beside `receive_kept_run`; until now a client in a lobby knew nothing of the run.
- **D8. "Otra vez" keeps the clave.** `_restart_solo` and `_rematch` put the run's kind and number back in `next_run` when it was a clave. It is the one exception to "A fresh run starts clean", which asks for a new number.
- **D9. No secret cay.** `SandbarIsland.furnish` asks `SecretRun.piece_at` for no piece when the kind is a clave. Everything else of that number stays as it was, because the secret has dice of its own. A friend may swear there was a map under that palm. Let him swear.
- **D10. The words of a normal run are shown.** They do not give the secret away (D9) and they help with a fault: "me pasó en *trova limonada garza yuca*" is a better report than none.
- **D11. In English it is "the code".** The English of the game keeps *key* for keys and has *cay* for cays (`docs/` rules and `test_el_ingles_parejo.gd`), and nothing else in the game is called a code.

## Settled while building (2026-12-31)

- **A phone's lobby** is full: the button stands in the row of "Empezar viaje" and "Cerrar partida", and the note under the address gives its place to the trip's line.
- **A phone's summary** has no room for a fourth thing beside "Otra vez" and the goal: "Copiar la clave" stands with the other doors at the side. On a computer it is beside "Otra vez".
- **A clave given up or left leaves no summary**, since only a run that counts has one (`LibretaKeeper.counts_now`), so "Otra vez" is only on a run that ended.
- **The list is `game/resources/clave_words.tres`**, at the root: a folder under `resources/` has to be a content type.
- **A message too long for the field** (200 letters) is pasted as the clave it carries, with its series.

## References

- **Shattered Pixel Dungeon** (`DungeonSeed.convertFromText`, `convertToCode`, `formatText`; `HeroSelectScene`'s seed window; `WndTextInput`): nine letters stand for a number, and any other text is hashed into one. Borrowed: any text is a trip, and typed trips are apart from the daily's. Rejected: letters (`ABC-DEF-GHI`) nobody can say over the phone; a wrong letter there opens another dungeon and says nothing.
- **Brogue CE** (`RogueMain.c`, `initializeRogue`; `MainMenu.c`, "New Seeded Game"; `SeedCatalog.c`): a seed typed as a plain number, and a version that says which dungeon it means. Borrowed: the version travels with the seed (`la-serie`). Rejected: the number.
- **DCSS** (`newgame.cc`, `_choose_seed`; `hiscores.cc`, `_score_file_name`; the manual's "Seeded play"): seeded games go in a score file of their own, and the seed's window says that the dungeon belongs to this version. Borrowed: both. Rejected: telling only in the manual that it is scored apart; ours says it in the window, before starting.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; wiki "World Customization/Don't Starve Together"): friends share a world by joining it, and world presets are chosen by whoever makes it. Borrowed: the host chooses for everybody and they read it in the lobby.

## Risks / Trade-offs

- **"No suma" may put people off.** The line says what for: "se va por gusto". The alternative is a shop of good numbers.
- **A number is worth less after an update.** The message's series says so; words read aloud carry no series, and then nobody knows. Accepted: at worst they play another trip.
- **The lobby made again takes a second**, and a client on a slow line sees the lobby empty for a moment, as after "Otra vez".
- **A long word** in the run menu: «Clave: » and the widest four words measure 257 px, and the menu is 168 wide. The frame grows with the line, up to 273 (`docs/v2/art/la-clave.md`); on a phone it is 440 wide and they fit.
