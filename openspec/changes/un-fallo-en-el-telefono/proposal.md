# un-fallo-en-el-telefono

## Why

`contar-un-fallo` lets a player tell us what broke, from the log the game keeps. On a phone it had nothing to tell: Godot keeps a log only on a computer unless it is asked to, and the trail that names the run only started when the game itself was the first thing on screen, which on a phone is the frame round it. A phone is also where we know least: every maker's is another, and none of them is on our table.

With the log on, a phone brings a lie of its own. It ends a program that is out of sight whenever it wants the memory, without telling it. Each of those would have been "the game closed suddenly last time".

The window was the computer's: letters of 7 pixels and buttons 18 high.

## What Changes

On a phone alone:

- The game keeps its log, with the trail of the run, as on a computer. The line about the machine also names the model of the phone.
- Going out of sight closes the trail and coming back opens it again. Only a session whose trail was open when it ended counts as a crash.
- "Contar un fallo" takes the whole picture, in the large letters, and its text moves under a finger. Its button is "Mandar": it opens the phone's own menu to send with (WhatsApp, the mail, whatever there is), and the text is copied too.
- The emulated phone's check ends the game both ways, out of sight and in the middle of a run, and reads which of the two the game says was a crash.

## Impact

- Specs: `phone-play`.
- `project.godot`: one line for phones. `RunTrail` and `FaultReport` get the two notices that only a phone sends.
- **Windows looks and works the same**: its setting, its window and what it counts as a crash do not change.
