## Context

The engine makes the window and draws the boot picture before any script runs, from `project.godot`. `GameShell.apply_display` then reads the player's settings and sets the whole screen or the window's size, by then under the title. A project may name one more settings file for the engine to read before the window (`application/config/project_settings_override`), and that file may be in the player's own folder.

## Reference games

- **Shattered Pixel Dungeon**: `desktop/DesktopLauncher.java` (`main`) reads the player's settings before the window exists and asks for it at the size and maximized state it had. For the whole screen it does not: a comment there says that it always starts in a window and switches afterwards, because starting on the whole screen gave trouble. Borrowed: the window's last size is known before the window is made. Rejected: the whole screen as a second step, which is the jump this change removes; Godot's start on the whole screen was tried on the screens below and gave none.
- **Brogue CE**: `platform/sdl2-platform.c` and `platform/tiles.c` (`initTiles`, `resizeWindow`): a small window is made first and then sized, and one as large as the screen becomes the whole screen by itself. Rejected: made and then sized is what we had.
- **DCSS**: the window's size and whole screen are options the player writes in a file read before the window (`tile_window_width`, `tile_full_screen`). Borrowed: a plain file of settings, read first and safe to delete. Rejected: that the player writes it.
- **Don't Starve Together**: our notes (`docs/REFERENCE_DST.md`) say nothing about how it opens; nothing is borrowed.

## Decisions

1. **The game writes what the engine reads.** `BootWindow.keep` leaves a few lines of project settings each time the window is sized, and only when they differ from those there. No setting of the player's is moved: `settings.cfg` stays the one that decides, and `apply_display` runs as always, so a wrong or old file costs one jump and no more.
2. **What the window is now, not what was dragged.** The game sizes its window by the settings each time it opens; the file says that size, or the wait and the title would differ.
3. **The picture at the title's size.** The engine stretches the boot picture to the screen's height and cuts what is left over at the sides; the title is enlarged by whole numbers with black around it. On 1366×768, 1600×900 or any 16:10 screen those differ, so there the file names a copy of the picture already enlarged and asks for no stretching. The copy is made again when the game's picture changes with a new version.
4. **Only on the first screen.** The engine opens there, so a window that was on another one leaves nothing, and the game opens as the first time.
5. **Only the player's own settings.** A shell with settings of its own (a test, a tool) leaves nothing.
6. **Tests that ask what the project says** read `project.godot` (`ProjectFile`): `ProjectSettings` now answers with this computer's last window.

## Risks

- A file cut short: it is written beside and renamed. One that cannot be read prints an error in the log and the game opens as the first time (tried).
- A place is counted from the corner of all the screens together, so with a screen plugged in or gone since then it can lie on another one, and the window would stay there. As it starts, `GameShell` brings a window opened at a kept place back to the first screen; afterwards it stays on whichever the player drags it to.
- The settings deleted and these lines not: the game would measure its window's title bar on the whole screen, where there is none. It measures as a window.
- A laptop taken off its large screen: the first start waits in the other size and the title puts it right, as before this change.
