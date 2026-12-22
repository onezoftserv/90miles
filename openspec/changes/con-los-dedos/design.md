# Design

**A frame round the game, not a second interface.** The phone needs a stick, buttons and native-resolution drawing; the game needs its 640×360. A `SubViewport` of that size holds `GameShell` untouched, and the frame draws round and over it. The alternative, a taller or wider picture for phones, would lay out every screen twice and let a phone see more of the island than a friend on a computer.

**The buttons are a gamepad.** `el-mando-a-la-mano` and `letras-con-el-mando` already made every screen of the game playable with one. An on-screen button sends `InputEventJoypadButton`, so the intents, the panels and the tutorials work as they are, and there is no third way to play to keep in step. `InputLabels` answers with the button's own picture, a letter of a small font of our own.

**Names, not paths.** Godot addresses a message by the node's path from `SceneMultiplayer.root_path`. The frame sets it to the inner view, so `GameShell/...` means the same on a phone and on a computer. Without it no phone could join. `phone_coop.tscn` plays both programs.

**Fingers go through the window.** Godot turns only the first finger into a pointer, and the thumb on the stick is usually first, so the frame routes fingers itself. It pushes a pointer's events into the outer window and not into the inner view: a view in a container learns from the outer window alone which control the pointer is over, and a button that was never under it does not press.

**Sizes.** On a 6.5 inch 20:9 phone one of the picture's pixels is about 0.19 mm. A finger wants 7 to 8 mm, so 32 to 40 pixels; the smallest button is 32 wide. The menus' own rows are 18 to 24, so a tap up to 14 pixels beside a button or a text field still reaches it (a field counts, or a tap on the name pressed "Listo" below it). Making the rows themselves taller is a later change.

**Crouch stays, run is distance.** Two thumbs cannot hold a third button. A tap crouches until the next one, and the stick runs when pushed well past its ring. The crouch is the game's own one-press latch (`PlayerInput`, always on for it on a phone), so a map, a note or a call between the two taps changes nothing; a latch on the glass let go of it each time its button was hidden. The setting that turns on both latches is left out of Comodidad on a phone: its run ends when the thumb rests half a second. Where the glass ends before the running distance, the thumb runs a little before the edge.

**A tap lasts three frames.** The game polls some buttons once a frame. A press and a release between two looks were lost.

**Leaving the app.** Android may end a program that is out of sight, and never says so. The run is written as the app leaves. Alone it is marked as closed, so it can be gone on with at once; with others the plain autosave is used, because closing also writes in whoever just joined.

**Built and played.** The export needs a project that imports a phone's textures. Only the build's copy of the project says so, because the setting would lengthen every import and the game has no such texture. The workflow's key is made for the run and thrown away. A phone takes an update only from the same key, so the owner needs one of their own before anybody else installs it; it never enters the repository. Godot's release program says nothing of a script's error, and closes on some of them, so the emulator plays a debug copy; `--debug` makes one for a phone that shows a fault nobody can explain.

**What a copy to try says.** The person with the phone has no console. The copy shows pictures a second, the longest one, how fast the world moves against the clock (below 97% the phone cannot keep up) and memory, and under them how many errors there were and the last one. A tap on the numbers changes between 60 and 30 pictures a second, so the player's own eyes can choose. A phone that falls behind makes at most 4 steps of the world a picture, so it slows down instead of freezing; the steps stay 60 a second, or a computer hosting the run would refuse what the phone sends.

**Reference games.** From memory, not read again for this change: Shattered Pixel Dungeon, made for phones first, keeps the play in the whole screen, shows its attack and pick-up tags at the edge only when they would do something, and draws its interface at its own scale over the pixel art. Borrowed: buttons that dim when they would do nothing, and an interface drawn apart from the picture. Rejected: tap to walk, which needs turns. Don't Starve's phone edition has a floating stick at the left and actions at the right. Borrowed: the same split. Rejected: a crafting column always at the side, because our bars are the thumbs'. Brogue CE and DCSS have nothing to take here: they are played by keys or by taps on a grid.

**What a tap means.** A near miss goes to the nearest button that is really on top where it would press; one that a window covers never counts, and a tap on a button that is grey now does nothing, as a click does. The lift goes to the button the finger landed on while it is near, because fingertips roll. Godot closes an open list on a click elsewhere only in a window of its own, so the frame closes it.

**The pause.** The frame itself always runs, and everything under it inherits that; the shell is set back to pausable, or the menu would open over a run that goes on.

**The code a phone compares.** The commit count of a branch is higher than main's after the branch is squashed into one commit, and a phone takes no lower code over a higher one. So a copy made off main carries the count of the commit of main it left from.
