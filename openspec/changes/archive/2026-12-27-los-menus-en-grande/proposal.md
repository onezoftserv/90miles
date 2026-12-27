# Proposal: los-menus-en-grande

## Why
With "Grande" a player reads the whole run from the sofa (`que-se-vea-de-lejos`), and then opens the run's menu and is back at letters of 8 pixels. The title, Ajustes, the lobby, the summary, "Recuerdos", the map and the libreta's route never grew. The worst of them is the first window of all: whoever needs large letters has to find "Comodidad" through three windows of small ones, on a first launch, before they have played a minute.

The phone has had a layout in large letters for each of those windows since 1.5's `a-la-medida-del-dedo` and the changes after it. A computer never got them.

## What Changes
- On a computer, whoever picks "Grande" gets those layouts in every window of the shell: the letters at 16 pixels, whatever is pressed at least 24 pixels high instead of a finger's 32, and what does not fit scrolls. Every button and setting that only a computer has stays in them: the screen's scale and full screen, every key in "Controles", "Guardar en un archivo", copying instead of sending.
- They work without a mouse and without a finger. Every button is reached with the arrows and with a gamepad, a text longer than its box is read on with up and down, and the map shows the whole island, so that there is nothing to drag.
- The first window has a button, "Letra grande", that is large before it is pressed. Pressed again it goes back. The name that was being written stays.
- A text longer than its box goes on one step for each push of a gamepad's stick, where one push used to be several, and by itself while the direction is held, as with the keys. This one is for both sizes: the credits, the report, the libreta and the summary read so with "Normal" too.
- The size is seen as soon as it is picked, from the title and in the middle of a run, with the focus where it was. In Comodidad it is now called "Tamaño de la letra".
- With "Normal" every window is the one its scene draws, piece by piece, and a test says so.

## Impact
- Specs: `ui-shell`, `phone-play` (six requirements that said "on a computer they stay as their scenes draw them"). "Large text" starts from the text of `que-se-vea-de-lejos`.
- Code: `finger_menus.gd`, `finger_map.gd`, `game_shell.gd`, `settings_screen.gd`, `pause_menu.gd`, `title_screen.gd`, `name_prompt.gd`, `oficio_screen.gd`, and the new `read_on.gd` for the texts that are read on. No scene is drawn again but the first window's.
- Drawing only: no setting is new, nothing is sent, and a run is the same with either size. With exactly 1 player, offline, all of it is the same. A phone's windows are as they were, but for the new name of this setting in Comodidad, the title's two columns, which a gamepad in hand now walks straight across, the ring round a list's rows, which a gamepad shows whole, "La balsa" and "Lo visto", which open with their row in sight, the list of oficios, which leaves room for the flag of a landed one, and the credits, the report, the libreta and the summary, which a gamepad reads one step a push and goes on reading while it is held.
