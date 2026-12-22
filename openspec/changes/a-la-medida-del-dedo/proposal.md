# a-la-medida-del-dedo

## Why

The menus were drawn for a mouse. On a phone their rows are 18 to 24 pixels of the picture, 3.5 to 4.5 mm, and a fingertip covers about 7. Their words stay in the small letters even with "Letra grande", which only a run listens to. This is the second piece of 1.5, after `con-los-dedos` made the game playable there at all.

## What Changes

- On a phone, and only there, a menu takes its own theme: the large letters, and buttons, fields, boxes and lists at least 32 pixels high with 4 between them.
- Each window is laid out again for it: as tall as the picture, its way out always at the bottom, and what does not fit in between scrolls under the finger.
- This change does the windows that nobody else is redrawing now: the name, the oficios, the pinta, the invitation, every yes-or-no question and Recuerdos with its Finales. The summary, the title, the pause menu, Ajustes, Sonido, Comodidad, Unirse, the lobby, the libreta and the credits follow when their new look is on main. "Cambiar teclas" is not on a phone.
- A list moves under the finger wherever it starts, also on a button, and a bar beside it says that there is more. In "Tu pinta" each row has an arrow at each side, because a finger has no arrow keys.
- The glass's back button stands in the bar while a menu is open, and is not shown over a window that has a way out of its own on a phone with no bars.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** Nothing here runs unless `PhoneFrame` started the game. The scenes and their scripts keep their nodes and their numbers; what changes, changes after they are ready, from `game/scripts/phone/`.
