# Design

**Reference games.** As in `en-un-dos-por-tres`: Shattered Pixel Dungeon covers every load with a picture and a word (`InterlevelScene.java`, from memory). Borrowed: every load on a phone, not only the long ones. Rejected: a thread for the whole load, because what is left is building nodes, which Godot does on the main thread only.

**D1. The line first, the work after.** The work blocks the main thread, so the line has to be on the glass before it starts: `LoadWait` waits for two drawn pictures. The signals that ask for a run go through `GameShell._load`, which on a computer is a plain call: the run is there when the signal returns, as every test and tool expects.

**D2. Gone as soon as it can be.** The first pictures of a run are its slowest. The line stays for two of them, then takes 0.3 s to clear, and fingers count from its first moment: a thumb that lands on the stick then walks.

**D3. Shaders under the line.** One pixel each, under the shade. Godot keeps compiled shaders on disk, so after the first launch this costs next to nothing. A test reads the folders and fails on a shader that is neither drawn ahead nor listed as drawn anyway.

**D4. A phone adds, it does not replace.** The line, its words and its place are `LoadWait`, which v1 has too. `PhoneWait` only asks for it at every load, draws the shaders and writes the times.

**Not here.** Landing on an island of a run under way stays as it is (made ahead, under the black of the crossing).
