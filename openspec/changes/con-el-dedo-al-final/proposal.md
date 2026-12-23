# con-el-dedo-al-final

## Why

The end of a run is the screen a player reads longest, and on a phone it was the computer's: letters of 7 pixels, five buttons 18 pixels high in one row, and a list 200 pixels tall in the middle of a picture that has room for more. After `lo-ganado` and `antes-de-zarpar` it is also where the next run is prepared, so a wrong press there costs a run set out without its keepsakes.

This is the next of the finger-sized menus (`a-la-medida-del-dedo`), now that the summary's new look is on main.

## What Changes

On a phone alone:

- The summary takes the whole picture. Its list has the room that the heading and the buttons leave, with the second row of totals (companions, texts, album) as its first line, and scrolls under a finger.
- "Recuerdos", "Tu oficio" and "Tu pinta" stand one over another at the right of the list, by the thumb. "Otra vez" and "Volver al inicio" are alone at the foot, so nobody starts a run when they meant to open a page.
- The scene and the libreta that play before it are in the large letters. The libreta turns its leaves by itself, and what was written last stays in sight.

## Impact

- Specs: `phone-play`.
- `SummaryScreen.inset_cap_px` (its constant, as a variable) is all that changes in the summary's own code.
- **Windows looks and plays the same**: the layout is in `FingerMenus`, which only a phone's frame calls.
