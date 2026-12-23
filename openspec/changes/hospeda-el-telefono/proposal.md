# hospeda-el-telefono

## Why

"Crear partida" already opens a game on a phone, but nobody can come in. The first address it offers may be the mobile network's, which reaches no one. Its lines speak of Windows and of copying, and what a person on a phone does with an invitation is send it by WhatsApp. If the owner shares their own Wi-Fi so that friends can join it, the lobby keeps saying that there is no network. This is the seventh piece of 1.5.

## What Changes

- On a phone the lobby never offers an address of the mobile network. With no Wi-Fi it says to join one or to share the phone's own.
- "Mandar invitación" opens the phone's own menu for sending, from the lobby and from "Desde otra casa". The text is copied too.
- The address follows the network: a Wi-Fi joined or shared while the lobby is open shows within two seconds.
- The lobby says that the run stops for everybody if the host's phone goes to another app. What the others see then, and coming back, is the next piece.
- The check on an emulated phone hosts a game, reads its networks and opens the menu for sending.

## Impact

- Specs: `phone-play`, `build-verification`.
- **Windows hosts as it did**: the same addresses, the same lines, the same copy button. Everything new asks `TouchNames.on` first.
- Four new lines, with their English.
