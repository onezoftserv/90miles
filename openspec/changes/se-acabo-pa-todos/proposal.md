## Why

A host who gives a co-op run up closes it for everybody. Their friends read "Se cayó la conexión", with a "Volver a entrar" that leads nowhere, and for thirty days their title says that the run waits for them. Nothing fell and nobody waits: the friend at the other end is told a thing that is not so, about somebody they know. Seen in an evening of two friends played on the newest game (2026-12-23), and between two real copies of it.

On the same page, a friend who went home reads "Murió (desconexión)". They did not die; they had dinner.

## What Changes

- The host tells the guests before giving a run up, as it does before leaving one for later, and waits for them 3 s at most.
- The guest reads "Se acabó el viaje" and "Quien hospeda lo dio por terminado.", with the way home alone. Their summary says that the run got this far and that what they won is theirs; the log says who left it there; the title no longer offers that run.
- The last way out a host picks is the one that happens, also while the word about the one before is on its way.
- A player removed after a disconnect reads "Se desconectó" on the summary, not "Murió".

## Impact

- Specs: `coop-networking` (one new requirement, one changed), `endings-progression` (two changed), `escape-routes` (one word: a removed player counts as dead, and is not said to be).
- Code: `CoopSession.tell_put_away(kept)`, `GameShell._abandon` and `_until_heard`, `RunSummary.CutBy.CALLED_OFF`, `HostLostScreen.tell_called_off`, `LibretaKeeper.put_aside`, `SummaryRow`.
- Network: `receive_put_away` carries one bool. Two different versions never play together, so nothing else changes.
- What a guest is paid does not change, and nothing about a death in co-op does.
