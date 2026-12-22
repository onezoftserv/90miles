# la-invitacion: getting a friend into the game from another house

## Why

There is now a Windows zip to hand out, and two people who are not technical get stuck between "Hospedar partida" and playing:

- The lobby gives one address, which only works in the same house. A friend elsewhere who types it waits ten seconds and reads that nobody answered, with nothing about why.
- Playing over the internet is one sentence: open a UDP port, give your public IP. It does not say which computer the port goes to, where the router's page is, or how to learn that IP.
- The friend has to be told what to press and to copy an address by hand.
- Once the run starts the host can no longer see any address, though a friend may still join.

## What Changes

- "Copiar invitación" copies a whole message: the version, what to press, the address. The friend copies it and presses "Pegar" on the join screen, which keeps only the address.
- "Desde otra casa" (lobby) and "Invitar" (the host's run menu) open the two steps with this computer's own numbers, check the public address the host writes and keep it.
- A join nobody answers says what that address needs: the house's address used from another house, a public address whose router is closed, or a house where Windows may be blocking.
- A version mismatch says who has to download the new game. The zip's LEAME says the same steps, and how to undo a "Cancelar" to the firewall.

## Impact

- Specs: ui-shell, net-platform.
- Code: `InviteScreen` (new), `LobbyScreen`, `JoinScreen`, `PauseMenu`, `NetPeers`, `NetBackend`, `EnetBackend`, `NetManager`, `NetFailure`, `GameSettings`, `net_backends.tres`, `en.po`, `LEAME.txt`.
- No outside service. The options that would need one are in `docs/reviews/2026-12-22-playing-from-another-house.md`.
- Solo: nothing to invite to; no window, no button.
