# Proposal: seguir-juntos

## Why
Since `la-pausa-larga` a solo run can be left and gone on with another day. A co-op run could not: when the host closed the game, or it crashed, the run was over for everybody. A run lasts longer than many evenings that friends can agree on.

## What Changes
- The host's game keeps the co-op run in a file of its own, with every player's part in it, by the rules of the solo save: the same island's shore, losses stay lost, a death is final.
- The host's run menu gets "Guardar y salir". The others read that the host saved the run, not that the connection was lost.
- "Hospedar partida" asks first whether to go on with the party's run. Its lobby says which run it is and who is missing.
- Each friend who comes in from the same install takes back their own part, at the start or at any time later. Nobody has to come back for the run to go on.
- Fixed on the way for solo too: Caridad's lesson and the gifts given once are kept for the player who earned them.

## Impact
- Specs: coop-networking, core-services, ui-shell.
- Code: `PartySave`, `PartySaveKeeper`, `RunSnapshot`, `IdentityRegistry`, `CoopSession`, `GameShell`, title, lobby, host-lost screen.
- Solo: its file, format and rules do not change; one player hosting alone can leave and go on too.
