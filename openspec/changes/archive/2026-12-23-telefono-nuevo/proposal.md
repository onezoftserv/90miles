# telefono-nuevo

## Why

Everything a player has lived through is in the game's own folder on the phone: the Experiencia, the Recuerdos, the finds, the run left halfway. Whoever changes phones, breaks one or puts the game in again starts from nothing, and nobody warned them. Phones are lost more often than computers.

## What Changes

On Android alone:

- The game lets Android's own backup keep its folder. On a phone with the backup turned on, that is the player's Google account, once a day at most; the next phone has it before the game is first opened.
- "Tus datos" and the privacy page say so, and that it is between the player and Google.

Nothing is added to the game: no account, no button, no server.

## Impact

- Specs: `phone-play`.
- `game/export_presets.cfg` (the Android preset), `PhonePrivacy`, `docs/release/privacy.md`, `docs/release/android.md`.
- **Windows is not touched.**
- `check_android.py` backs the game up on the emulated phone, takes it away, installs it again and goes on with the run.
