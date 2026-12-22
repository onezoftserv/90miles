# vuelve-a-entrar: a lost connection says what is happening and leads back in

## Why

Playing co-op over a bad connection (`lo-que-ya-llevaba`) showed that the run survives it, but the player is told nothing:

- A connection is given up only after 15 to 30 seconds of silence. Until then nothing on the client's screen says the host has gone quiet. Everyone else stands still, the player's own body walks on, and when the host is heard again it is thrown back to where it was.
- Once it is given up, the screen offers only "Volver", to the title. The player's body waits 90 seconds for them, and nothing says so: they have to find "Unirse", type the address again and hope.

## What Changes

- After 2 seconds without a word from the host, a client's notice row says so for as long as it lasts, their player stands still instead of walking into a place they will be thrown back from, and the row says once that the signal is back.
- The host-lost screen of a run offers "Volver a entrar" first, straight back to the same host, and says that the body waits 90 seconds. A failed try stays on the join screen with the address in it.

## Impact

- Specs: coop-networking, ui-shell.
- Code: `PlayerNet`, `HostWatch` (new), `RunHud`, `HostLostScreen`, `GameShell`, `hud_text.tres`, `en.po`.
- Solo: there is no host to lose; nothing shows and nothing waits.
