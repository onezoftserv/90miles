## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). The menus, looked at one by one:

- The title's name is the headings' letters at twice their size, so its pixels are four times the size of the picture's behind it, now that the picture is Havana at sundown.
- Nine buttons of one size in one column: "Créditos" weighs as much as "Jugar solo". With a run to go on with, the column climbs over the horizon.
- The panel that explains a button stands far from it, always in the same place, and is as wide for four words as for thirty.
- In Ajustes each choice stands a line under its name, a wide button for one word, so the window fills the screen. In a run the same window is half as wide and its rows touch its frame.
- A volume is a number between two buttons.
- The box of every check box stands 2 px over its words, and 12 px away from them.
- The caret of a text field stands on the first letter of what is written.
- The Controles card is three columns of plain words with nothing to lead the eye across, while the HUD draws every key as a cap.
- An error is a flat red strip with its words against the edge, the one box that is not of the window kit.

## What Changes

- A logo is drawn for the game: "90 Millas" in the leaning letters of a baseball shirt, lit by the sundown behind it, over a wave with a raft on it (`tools/art/logo.py`).
- Every button of the title and of the run menu has a picture of its own before its words (`tools/art/ui_kit.json`, a new kind of piece, `picture`).
- The title's ways to play stand in one column and the other four buttons in two under them, all below the horizon. The explaining panel, and the red band under it, stand beside the focused button.
- The goal for next time (`una-meta-a-tu-alcance`), which stood bare over the clouds and the city, is on a dark plate as wide as its words, with the objective's flag before it.
- Ajustes, Comodidad and Sonido put each choice beside its name, with a rule under the heading and between groups. Ajustes is as wide in a run as on the title.
- A volume is ten cells between its two buttons, with its number at the end.
- The Controles card draws its keys and buttons as caps, on rows with a band under every other one.
- A menu's window in a run has room round its rows. Check boxes stand level with their words, and the caret stands after what is written. The red band is a window of the kit.

## Impact

- Specs: `ui-shell`.
- Code: the title, the run menu, `SettingsScreen`, `ComfortScreen`, `SoundScreen`, `ControlsCard`, `JoinScreen`, `MenuLook`, the theme, a new `LevelBar`. Every node keeps its name.
- Drawing only: no setting, rule, text or message changes. The lobby, the libreta, the map and the credits come next.
