> v2. Second of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Needs `sacar-del-grupo`. Written on 2026-12-23 against main; check the file names again before starting.

## Why

A solar with two doors is still one patio. Yuni hosts with a copy that has a platform behind it. Robertico comes in by his invitation, and Papo, on a phone in the same house, by the address. Today a party has one way in, so she would have to choose which of the two plays.

This change makes room for several. The platform itself comes later, in `por-steam`: here a pretend one stands in, so all of it is tested with no account.

## What Changes

- **One party, several ways in.** A new peer for the host joins several server peers into one. A way opens and shuts in the middle of a trip, and one that dies takes only its own people.
- **The host's screens say which ways are open.** Where the address was, a shut one leaves "Abrir también por dirección". "Invitar" opens a page with the ways in. With none open: "Ahora mismo no puede entrar nadie."
- **Shutting a way asks first** when somebody came by it, and names them.
- **"Conectar" remembers the friend** it was trying, and does not take their name for an address.
- **Lines true of each way**: who did not answer, the lobby's note, the title's hints.
- **A friend never waits long for a frozen host**: ten seconds from its first answer, after "Toc, toc" too; then ten to be asked who they are, and ten more to be let in.
- **A kept trip opens again the ways it had.**
- **What a player notices today:** nothing. The copy without a platform and the phone keep the peer, the screens and the words they have.
- **Solo:** opens no way in, ever.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `net-platform`: ADDED "One party, several ways in", "The ways of a party", "Shutting a way in", "What the game asks of a friend's line" and "What the platform hears of the party"; MODIFIED "Join timeout" and "Failure reasons".
- `ui-shell`: ADDED "The ways in, on the host's screens", "Shutting the address asks first" and "Words for each way in"; MODIFIED "Lobby", "Join screen", "The last address", "The address to give a friend", "Inviting from the lobby" and "Inviting from another house".
- `coop-networking`: ADDED "A kept trip opens its ways again".

"Failure reasons" and "Lobby" start from the text of `sacar-del-grupo`; "Join timeout", "Join screen" and "Inviting from another house" from that of `toc-toc`. Neither is archived. The rest start from `openspec/specs/`.

## Impact

- New: `game/scripts/net/party_peer.gd`, `party_backend.gd`, `game/scenes/shell/ways_screen.gd` and `.tscn`, `game/tests/helpers/fake_party_backend.gd`, and tests.
- Changed: the seam in `game/scripts/net/`, `net_manager.gd`, `coop_session.gd`, the shell, lobby, join screen, title and run menu, the kept trip, `net_backends.tres`, `NetHarness`, `ShellHarness`.
- No new network message, so no two copies differ by this.
- About 2,700 lines: 1,110 of code, 70 of texts, 1,370 of tests, 150 of documents. No art. Three pull requests.
