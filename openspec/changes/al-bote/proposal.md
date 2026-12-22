## Why

In co-op the run ends for everybody, but only the host decides when the next one begins. The host's "Otra vez" closed every friend's screen on the spot: the ending's scene half read, the prizes, the level, the Recuerdos page where they were choosing what to bring. The host had read theirs; the friends had not. And once in the lobby there was no way back to what they won, nor to the keepsakes for the run about to start, short of leaving the party.

Leaving was also the easiest thing to do by accident. On a client's summary the button in focus was "Volver al inicio", and in a client's lobby it was "Salir": one careless press and they were out.

## What Changes

- The host's "Otra vez" closes nothing of a friend's. Their summary says another run is getting ready and offers "Al bote"; they go when they are done.
- The host's lobby says who is still "(mirando lo que ganó)", so the host can wait or start.
- "Recuerdos" opens from the lobby, in one row with "Tu oficio" and "Tu pinta", for the host and the friends.
- What a player chooses on the summary or in the lobby comes along to the run.
- The focus of a client's summary is on "Recuerdos" and that of their lobby on "Tu oficio".

## Impact

- Specs: `endings-progression`, `coop-networking`, `ui-shell`.
- Code: `game_shell.gd`, `summary_screen.gd`, `lobby_screen.gd/.tscn`, `coop_session.gd` (one RPC from a client in the lobby), `recuerdos_keeper.gd`. What a death means in co-op, saves and the run itself do not change.
