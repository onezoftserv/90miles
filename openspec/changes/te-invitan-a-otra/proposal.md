> v2. Third of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Needs `mas-de-una-entrada`. Written on 2026-12-23 against main; check the file names again before starting.

## Why

You are alone on the third island, with a crab in the pan, and Yuni invites you to her raft. Today the game keeps the invitation and says nothing. You find out two hours later, when you go back to the title and it takes you, without asking, to a party that has gone home.

By address this hardly happens: the only invitation that comes from outside is `--connect=`. Through a platform it is how friends will come in, in the middle of anything.

## What Changes

- **Alone, the game asks at once and stops while it asks:** «¿Dejar este viaje y unirte a Yuni?», with «Me quedo» and «Me uno».
- **With friends nothing stops and nothing covers the game.** One line says who invites you, and the question is the first thing in the menu. A window over somebody with a crocodile beside them can kill.
- **«Me uno» keeps the run first.** A lone player's or a host's run waits on the title. A guest's party goes on without them, and from the second island on the guest first reads what the trip left them, as whoever leaves by the menu does. If the run cannot be written, you stay and are told.
- **When the run cannot be put down** (on the open sea, with the patrol, on the ground) one line says when it will ask.
- **It looks before it asks.** A full party, one that has closed or one with another version is said, and nothing is asked.
- **Two invitations are remembered**, the one being asked and one behind it.
- **In the lobby, on the summary and when the host is lost** it asks too if there is something to leave, and goes straight in if there is not.
- **If the other party does not answer**, whoever left a friend's run has "Volver a entrar" while their body waits.
- **Fixed on the way:** an invitation taken while a run was still loading was undone by that run.
- **Solo:** all of it, offline. No connection opens before the player says yes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `net-platform`: MODIFIED "Join requests from outside the game"; ADDED "Two invitations are remembered", "A look before asking".
- `ui-shell`: MODIFIED "What a stop costs"; ADDED "An invitation during a run", "When the run cannot be put down", "An invitation with no run under way", "Back to the party one left".

Both start from `openspec/specs/`.

## Impact

- New: `game/scripts/net/invitations.gd`, `net_look.gd`, `game/scripts/ui/invite_words.gd`, `game/tests/unit/test_te_invitan_a_otra.gd`, `test_te_invitan_a_otra_solo.gd`, `test_te_invitan_a_otra_net.gd`.
- Changed: `game/scenes/shell/game_shell.gd` (most of it), `title_screen.gd`, `lobby_screen.gd`, `summary_screen.gd`, `join_screen.gd/.tscn`, `game/scenes/ui/pause_menu.gd/.tscn`, `confirm_box.gd`, `host_lost_screen.gd`, `game/scripts/net/net_backend.gd`, `game/scripts/autoload/net_manager.gd`, `game/tests/helpers/fake_net_backend.gd`, `tools/text/en_menus.json`, `game/locale/en.po`.
- No new network message, no new autoload, nothing new on disk.
- About 1,080 lines: 430 of code, 60 of texts, 470 of tests, 120 of documents. No art. Two pull requests.
