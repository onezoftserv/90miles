# Design: vuelve-a-entrar

## References

Shattered Pixel Dungeon, Brogue CE and DCSS are played on one machine, so they have no line to lose; their clones were not available in this session and no file is cited. Don't Starve Together keeps a player who leaves a server as the same survivor when they join again (wiki page "Dedicated Server"). Borrowed: the way back leads to the same body. Rejected: joining again without asking, which would loop on a host that has closed its game.

## Decisions

1. **2 seconds.** The host writes each player every frame, so silence is a stopped line, not a slow one: at 300 ms there and back with 5% loss the state still arrives many times a second. It is also what `PredictionBuffer` holds (120 intents), so past it a player who walks on cannot be replayed and is thrown back.
2. **The player stands; the intents stop.** Predicting without a host is a lie told to the player. Nothing is sent while waiting, and the numbering goes on from where it was.
3. **The silence is counted in physics steps**, so a client's own freeze (an island loading) does not count as the host's.
4. **"Volver a entrar" always shows after a run.** The client cannot tell a host that closed the game from one whose line dropped, hence "si la partida sigue abierta". Leaving the lobby keeps the screen as it was: nobody has a body there.
5. **Through the join screen**, which already says "Conectando…", every reason a join fails, and keeps the address for another press.

## Left out

- The host and the others see a silent friend stand still until the drop is noticed (15 to 30 s), then "Desconectado", as before. A mark for it would need the host to send one more state for each player.
