# me-estan-llamando

## Why

A phone rings. Android stops the game while another app is in front, and nobody else is told. Measured between two programs with a 40 s call:

- **A friend's phone leaves.** The others see "Sin señal" after 2 s and "Desconectado" after 30 s, while whatever hunts on the island goes on hunting a body with nobody at the keys. Back at the phone, the run looks frozen for 31 s until the game understands that its line is dead, and then offers to join again.
- **The host's phone leaves.** Everybody is thrown out after 30 s to "Conexión perdida". Back at the phone, the host finds them all dropped.

This is the sixth piece of 1.5.

## What Changes

- A phone that is about to be stopped says so first. For a friend, the others read that they are on the phone, and their body waits 3 minutes, down and left alone, as that of a dropped player does. For the host, everybody else gets a window that says the trip stops until they hang up, and waits up to 3 minutes; the run goes on where it was.
- Back after more than 8 s, a friend's phone joins the same game again by itself, into the same body. Back sooner, it goes on as if nothing had happened.
- The same in the lobby, where a host sends the invitation from another app.

## Impact

- Specs: `coop-networking`, `phone-play`.
- **Windows looks and plays the same with no phone in the party**, which in v1 there cannot be: only a phone says that it leaves. The host, on any system, has to understand it, so the message, one more synced yes-or-no on each player and the wait are in the shared code.
- Two lines on the notice row, a state word in the teammates' list and the window's text, in Spanish and English.
