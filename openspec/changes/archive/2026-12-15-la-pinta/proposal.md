# Proposal: la-pinta

## Why

Milestone G and the `player-looks` task ask for "choosing your look in the lobby": "the player picks man or woman, skin, hair and clothing colour in the lobby (a title-screen screen in solo)". Today the look is fixed by the seat: seat 1 is always the dark-skinned man with short hair, seat 2 always the same woman, and so on (`BodyArt.slot_looks`). A solo player is always seat 1.

## What Changes

- **A pinta** (`Pinta`, a short string `"body:skin:hair"`, e.g. `"body_woman:1:hair_3"`): man or woman, light, olive or dark skin, and one of the pack's eight hairs. Empty means the seat's usual look. `Pinta.checked` refuses anything off the lists. The companions' heads and the olive cap stay theirs.
- **"Tu pinta" window** (`PintaScreen`): body, skin and hair rows that step through their lists (press, Enter or right steps forward, left steps back), the figure walking beside them in the seat's colours, "La de siempre" to go back to the usual look, and "Volver". Each change is saved at once (`GameSettings.pinta`, `[player] pinta`). It opens from a "Tu pinta" row in Ajustes (the title's, which covers solo) and a "Tu pinta" button in the lobby.
- **Everyone sees it.** A client sends its pinta with its join request, and again whenever it changes in the lobby (`CoopSession.change_pinta`, `request_pinta`). The host checks it and puts it in the player spawner's data, so every peer, including one that joins late or rejoins, draws the same look (`PlayerBody.pinta`, `PlayerLook` composing `Pinta.apply(slot look, pinta)`). Once the run starts the look is fixed.
- **Clothing keeps the seat colour.** The doc's "clothing colour" is the one part not picked: the seat colour is how players tell each other apart on the HUD, name tags and the map (art-pass "Four slots, four looks"), so a picked look keeps the outfit and its seat colour.

## Capabilities

### Modified Capabilities
- `ui-shell`: ADDED "Tu pinta".
- `art-pass`: ADDED "A picked look".

## Solo

`test_la_pinta_solo.gd` uses exactly 1 player, offline, through the shell: it picks a look in the title's Ajustes, starts a solo run, and the player is drawn in it.

## Impact

- New: `scripts/art/pinta.gd`, `scenes/shell/pinta_screen.{gd,tscn}`.
- Code: `coop_session.gd` (join request's fourth argument, `_pintas`, spawn data, `change_pinta`, `request_pinta`, `pinta_of`), `player.gd` (`pinta`), `player_look.gd`, `game_settings.gd`, `settings_screen.{gd,tscn}`, `lobby_screen.{gd,tscn}`, `game_shell.gd`; menu lines in `tools/text/en_menus.json`.
- Drawing only: a pinta never changes a rule, meter or hitbox.
- Tests: `test_la_pinta.gd` (rules, setting, window, a host and client in the lobby over ENet), `test_la_pinta_solo.gd`.

## Out of scope

- Unlockable hairs, hats and outfits found in runs, and beards and moustaches (the rest of `player-looks`). There are no extra parts to unlock yet.
- Picking the clothing colour (see above).
- Each background's outfit and signature item (`player-looks`, first half).
