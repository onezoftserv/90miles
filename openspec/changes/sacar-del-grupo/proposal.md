> v2. First of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Stands on `la-firma`, built for v1. Written on 2026-12-23 against main; check the file names again before starting.

## Why

Four friends are on the raft and one of them has gone to have dinner, or came in through a friend of a friend and is throwing the water over the side. Today whoever hosts can only close the game for everybody. Nothing else works: whoever is cut off is offered "Volver a entrar" and can take their body back, even with the party full.

With an address passed by hand it hardly ever came up. With an invitation that opens in any house, it will.

## What Changes

- **"Sacar del grupo"** in the lobby and "Sacar" in the run menu, for whoever hosts, when somebody else is aboard. It asks first. There is no vote.
- **They leave at once and what they carried stays**: on the ground, or at sea with whoever is aboard. Their keepsakes go with them.
- **They are told why and keep what they won.** Their screen says it, with no way back offered.
- **They cannot come back that evening**, until whoever hosts goes back to the title.
- **They are not among the dead**, nor in the kept trip.
- **The others read one line:** "Yuni ya no está en el grupo."
- **Solo:** nothing. A host alone has no such button.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: MODIFIED "Lobby", "Run menu", "The way back into a run"; ADDED "Putting somebody out", "The screen of somebody put out".
- `coop-networking`: MODIFIED "Disconnect handling"; ADDED "Somebody put out of the group", "What somebody put out was carrying", "Refused for the rest of the party", "Somebody put out of a kept trip".
- `net-platform`: MODIFIED "Failure reasons".
- `secret-cay`: MODIFIED "A leaver's secret items".
- `endings-progression`: MODIFIED "A run that goes on without its player".

"Failure reasons" starts from the text of `toc-toc`, which is built and not archived yet, and goes to the archive before this one. The rest start from `openspec/specs/`. The requirements that `la-firma` modifies in `coop-networking` are not touched: the added ones say where somebody put out is the exception to them.

## Impact

- New: `game/scripts/net/refused_list.gd`, `game/scripts/net/leaver_bag.gd`, `game/scenes/ui/put_out_screen.gd/.tscn`, `game/assets/art/ui/menu_sacar.png`, seven test files.
- Changed, the most: `game/scenes/net/coop_session.gd`, `scenes/shell/game_shell.gd`, `lobby_screen.gd/.tscn`, `scenes/ui/pause_menu.gd/.tscn`, `scripts/run/party_save_keeper.gd`, `party_save.gd`. A little: `identity_registry.gd`, `net_failure.gd`, `net_backends.tres`, `inventory.gd`, `companion_keeper.gd`, `island_travel.gd`, `capture_scene.gd`, `animo_places.gd`, `host_lost_screen.gd`, `summary_screen.gd`, `summary_row.gd`, `run_summary.gd`, `recuerdos_keeper.gd`, `guest_book.gd`, `libreta_keeper.gd`, `friend_watch.gd`, `finger_menus.gd`, `phone_frame.gd`, the texts.
- About 1,640 lines: 640 of code, 80 of scenes and texts, 760 of tests, 160 of documents. One picture of 11 by 11. Two pull requests.
