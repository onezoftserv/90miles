# Design: letras-con-el-mando

## Reference games

- **Shattered Pixel Dungeon** (`PlatformSupport.java`: `setOnscreenKeyboardVisible`; `ControllerHandler.java`): text fields call the phone's own keyboard, and a gamepad moves a pointer; on a computer nothing opens for it. Rejected: a computer has no keyboard of its own to call that is there on Windows, Linux and a television alike.
- **DCSS** and **Brogue CE** ask for a name on a keyboard and have no gamepad play that we found.
- **Don't Starve Together**: the wiki's "Controls" page says nothing of writing with a gamepad, so nothing rests on it.

## Decisions

**D1. One window for every field.** `PadKeyboard.serve(field, kind, heading)` is one line where a field is made. It writes only in the field, and "Listo" is the field's own `text_submitted`, so each window keeps its rules: the name is cleaned, the address is checked, and a bad one is refused with the same message.

**D2. It opens on a gamepad's A only.** Enter on a focused field already writes with the keyboard, and a click means a mouse and a keyboard are at hand.

**D3. The order of a keyboard, not of the alphabet.** It is the one most players know from a console and from a phone. Letters go round the edges, so none is more than five steps across.

**D4. Large and small by themselves.** The first letter of a name and the one after a space are large; "Mayús" changes the next one.

**D5. The address is kept as it is tried, not as it works.** A friend who had not opened the game yet is the commonest failure, and the same address is right a minute later. It stays in this install's settings, checked when read.

**D6. Letters apart.** Pixelify Sans joins f with i, l and f. At 16 px the joined shape reads as an A or an R, so the joining is off in the font's import.
