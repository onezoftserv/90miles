# los-ajustes-al-dedo

## Why

After `a-la-medida-del-dedo` and `con-el-dedo-al-final`, a phone still has windows drawn for a mouse: Ajustes, Sonido, Comodidad, Unirse, the credits and the one that says the connection was lost. Their buttons are 14 to 21 pixels of the picture, under 4 mm, and their words are the small letters. A player goes to Ajustes on the first day, for the language or the volume.

## What Changes

- On a phone, and only there, those six windows are laid out for a finger: the large letters, whatever is pressed at least 32 pixels high, and the way out always in sight.
- A volume's "-" and "+" are 44 pixels wide, and the ten cells between them are drawn at twice their size.
- The credits take all of the picture and scroll under the finger.
- In Unirse the red band that says what went wrong has the room for the longest reason there is.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** The layouts are in `game/scripts/phone/finger_menus.gd`, which only `PhoneFrame` calls. No scene and no script of these windows changes.
