## Why

The menus were given a click for every button, and nothing for what a button cannot know. A guest whose host's line dropped stood in front of a window in total silence, with even the music gone. A join that nobody answered said so in red, ten seconds after the press, to somebody who was looking at their phone by then. A run put away for tomorrow sounded the same as shutting the menu. "Sonido" let a player turn four volumes with no way to hear three of them.

## What Changes

- **The host's line drops**: a tone that sinks and a plug pulled out, or the libreta shut and tied when the host kept the run for another day. The title's tune comes up under that window, as the spec already said it should and it never did.
- **No, nobody and yes**: a wrong address, a key the game keeps, a locked oficio, a keepsake not found, a run that cannot be kept now, all say no with the buzz the HUD already uses. A join that fails is the engaged tone of an old telephone. The router that opens the port says so when it answers.
- **Papers**: a sign is a page as it opens and is put down as it closes; each line of the landing card is a pencil's; the storyteller's card on the HUD comes in with a flick, unless what it tells of was heard by itself.
- **The lobby**: whoever joins hears themselves sit down, the host's call to another trip is the conch, and a friend who settles on a new shirt says one syllable.
- **Volumes**: the ambience is tried with one small wave, the music with four plucks (while a paused run has its own frozen), the voices with a syllable of the player's own.
- **Small things**: a held direction ticks at a walk; Enter in a field, the gamepad's letters, a shirt tried on and the list of things to make are heard; "Volver a entrar" and "Guardar y salir" are presses and not steps back.
- Eight new sounds, eleven files with their takes, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `MenuSounds` (`say`, papers, the lobby, volumes) and its numbers; one line in each screen that has something to say; `SoundScreen.stepped`, `PadKeyboard.typed`; `GameShell._on_host_lost` asks for the shell's music. Client-side only: nothing is sent, and the simulation never knows.
