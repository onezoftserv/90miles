> v2. Fifth of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Needs `sacar-del-grupo`, `mas-de-una-entrada`, `te-invitan-a-otra`, `lo-dicho-tarde`, `la-copia-de-steam` (the add-on, the build, `SteamLink` and the list of names) and an account with an app number. Groups 1 to 8 of its tasks need no account; 2 and 3 not even the Steam copy. Written on 2026-12-23 against main; check the file names again before starting.

## Why

Robertico and Yuni live an hour apart. For him to get on her raft today, a router has to say yes, or the two send each other messages to paste. With Steam she presses "Invitar amigos", picks his name, and he is aboard.

## What Changes

- **"Invitar amigos".** Whoever hosts from the Steam copy opens a party that friends enter from any house, by invitation or by "Join game" on Steam's own list. Where Steam's window is turned off, the game shows a list of its own.
- **An invitation opens the game**, or takes you in with it open. In the middle of a trip it asks first (`te-invitan-a-otra`).
- **Only who was let in.** The host's game hangs up on an account that is not in the party's lobby, or was put out, before a word is said.
- **Your account is you.** Drop on the PC, come back on the Deck: the same body, and the same part of a kept trip.
- **"Volver a entrar"** works after the host closes and opens again, with no new invitation, if the host is on your list.
- **Steam closed, old, or without the game:** a line for each, and the way by address opens by itself.
- **An old connection is let go of,** in every copy. ENet never minded; Steam's may.
- **The plain copy and the phone** play and read as before.
- **Solo:** nothing. No lobby, no question, no wait for Steam.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `net-platform`: MODIFIED "Platform backend", "What the platform hears of the party" and "Failure reasons"; ADDED "An installed peer is let go by its request", "The Steam copy's backend", "A lobby for the party", "Coming in by the lobby", "Who may call the host", "The host lost, and the way back" and "Invitations from Steam".
- `coop-networking`: MODIFIED "Reclaiming a player" and "Coming back to the party's run"; ADDED "The account of whoever comes by Steam".
- `ui-shell`: MODIFIED "The ways in, on the host's screens"; ADDED "Inviting a Steam friend" and "Words of the Steam copy".
- `build-verification`: ADDED "The names asked of the add-on".

"Platform backend" starts from `openspec/specs/`. "Reclaiming a player" and "Coming back to the party's run" start from `la-firma`, which is built and goes out with v1; the other three from `mas-de-una-entrada`, which is not built. Neither is archived: take their texts again before starting.

## Impact

- New: `game/scripts/net/steam_backend.gd`; `game/scenes/shell/invite_friends_screen.gd` and `.tscn`; `game/tests/helpers/fake_steam_peer.gd`; tests.
- Changed: the seam in `game/scripts/net/`, `net_manager.gd`, `coop_session.gd`, `party_save_keeper.gd`, `net_backends.tres`, the shell and three of its screens, `fake_steam.gd`, `tools/build/steam_names.json` and `steam_names.gd`, `LEAME-STEAM.txt`, the guides, `docs/release/steam.md`.
- No new network message.
- About 2,750 lines: 1,020 of code, 60 of texts, 1,480 of tests, 190 of documents. No art. Four pull requests; the last one waits for the account.
