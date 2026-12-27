> v2. Sixth and last of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Needs `por-steam`. Groups 1 to 4 of its tasks need only what comes before it (`te-invitan-a-otra` and the `SteamLink` of `la-copia-de-steam`), and nothing before group 8 needs an account. Written on 2026-12-23 against main; check the file names again before starting.

## Why

Yuni is on her third island with room on the raft, and Robertico has just opened the game. He does not know. He has to ask her, she has to leave the crab and invite him. In any solar you see from the stairs who has the domino table out, and you go down.

## What Changes

- **"Unirse" lists who is playing.** "Yuni · Isla 3, día 4, 2/4": one press and you are in, with no invitation, no address and no keyboard. A party that is full, or of another version, looks closed and says why before you try.
- **The list stays still.** Nothing moves under the finger. A party that ends says so in its place.
- **Your Steam name, until you choose one.** The first question proposes it. It is never written to the settings.
- **Steam's friends list says where you are:** "Isla 3, día 4, a solas". Friends in one party show together.
- **Alone, the game waits under Steam's window**, on its menu, as it does under any other window.
- **"Contar un fallo" takes out** the names of the friends it listed and the numbers of Steam accounts and parties.
- **The plain copy and the phone** look and play as before.
- **Solo:** the name, the friends list and the wait. With Steam closed or offline, nothing changes and nothing is said.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: ADDED "Friends who are playing", "The list of friends stays still" and "The name a platform gives"; MODIFIED "The last address", "Words of the Steam copy", "First-launch name", "Player name" and "No name and no address in the report".
- `net-platform`: ADDED "The parties of one's friends" and "What Steam's friends list says".
- `coop-networking`: MODIFIED "A solo run waits for its player".

"The last address" starts from the text of `mas-de-una-entrada`, "Words of the Steam copy" from `por-steam`, and "No name and no address in the report" from `la-firma` and "First-launch name" from `los-menus-en-grande`, which are built. None of the four is archived: take their texts again before starting. "Player name" and "A solo run waits for its player" start from `openspec/specs/`.

## Impact

- New: `game/scripts/net/friends_playing.gd`, `friend_party.gd`, `game/scenes/shell/friend_list.gd` and `.tscn`, `game/scripts/ui/given_name.gd`, `game/scripts/store/friends_text.gd`, `tools/build/friends_list/` (three texts for Steam and their test), tests.
- Changed: `join_screen.gd/.tscn`, `game_shell.gd`, `title_screen.gd`, `name_prompt.gd`, `settings_screen.gd`, `game_settings.gd`, `fault_report.gd`, `net_backend.gd`, `net_look.gd`, `steam_backend.gd`, `steam_names.json`, `steam_link.gd`, `net_backends.tres`, `fake_steam.gd`, `tools/text/en_menus.json`, `game/locale/en.po`.
- No new network message, no new autoload, nothing new on disk.
- About 1,650 lines: 800 of code, 30 of texts, 700 of tests, 120 of documents. No art. Two pull requests, and a third if the evening with two accounts finds something to mend.
