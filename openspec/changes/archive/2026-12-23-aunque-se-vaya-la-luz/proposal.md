## Why

A kept run is there for the day the game stops without warning, and three things failed on exactly that day:

1. **A run's end could vanish.** At a death the kept run was deleted first and the profile written after. A power cut between them lost both: no run to go on with and no trace that it was ever played. A full disk did the same: the profile could not be written, and the kept run went anyway.
2. **A crash could cost the run after all.** For up to 9 s after a crash the file still says that another window plays the run, so the title shows no "Seguir el viaje". "Jugar solo" then asked nothing, and picking an oficio wrote the new run over the kept one. "Hospedar partida" did the same to the party's run. "Otra vez" on the summary did it to a run that another window had left for later meanwhile.
3. **The miles were forgotten.** The furthest mile reached at sea was not in the kept run, so after going on the summary told a shorter journey than the one sailed.

## What Changes

- **The end is in the profile first.** The kept run's file goes when the summary is left, not at the death, and only once the profile is saved. A kept run whose end the profile's log already has is over: it is not offered, not gone on with, and its file is deleted.
- **A new run asks whenever it could cost a kept one**: also in the seconds after a crash, and when another window left a run while this title was up. A yes is for that run as it was then, and nothing else is ever written over. A new run whose file is taken is kept from the moment the file is free.
- **The title takes an offer back** when another window has gone on with the run or ended it.
- **The furthest mile goes with the run**, solo and the party's, and the host tells it to whoever joins. A run that did not land never reads the last mile, which a crossing cut short at its very end rounded up to.
- **Solo:** every rule is the same for one player offline. The party's file belongs to a host, who may be alone.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: MODIFIED "The solo run kept in a file"; ADDED "No kept run is lost unasked" and "A new run waits for its file".
- `coop-networking`: MODIFIED "The party's run kept by its host" (when its file goes).
- `endings-progression`: ADDED "The furthest mile goes with the run".

## Impact

- `scenes/shell/{game_shell,title_screen}.gd`, `scenes/ui/pause_menu.gd` ("Guardar y salir" is not there while the run isn't kept), `scripts/run/{run_save,run_save_keeper,party_save_keeper}.gd`, `scenes/net/coop_session.gd` (one world-state key).
- Tests: `test_aunque_se_vaya_la_luz.gd`, `test_aunque_se_vaya_la_luz_net.gd`; the two older tests that read the file during the summary now read it after.
