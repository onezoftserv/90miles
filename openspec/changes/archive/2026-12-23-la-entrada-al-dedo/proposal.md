# la-entrada-al-dedo

## Why

The title, the lobby and the pause menu are the last windows on a phone drawn for a mouse. They are also the first ones everybody sees. The title's nine buttons are 20 pixels of the picture high, in a column on one side, beside a hint that follows a mouse a phone does not have.

## What Changes

- On a phone, and only there, the title has two columns, each under a thumb: what is played alone at the left and with others at the right. Ajustes, Controles, Créditos and Salir are a row at the foot. What the chosen button does and the raft are between the columns.
- What went wrong stands over them in one line, clear of every button.
- The pause menu has "Seguir" across its top and the rest two and two, so that all of them are in sight.
- The lobby has the finger's rows, with the raft and its people as they are.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** The layouts are in `game/scripts/phone/finger_menus.gd`, which only `PhoneFrame` calls. No scene and no script of these windows changes.
- The check on an emulated phone taps the buttons where they are now.
