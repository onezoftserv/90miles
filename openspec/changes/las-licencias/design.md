# Design

**Reference games.** From memory, not read again for this change: Shattered Pixel Dungeon has a page of credits with links to each licence and to its own source; on a store its copy says no more. Brogue CE and DCSS ship text files beside the program, as our Windows copy does. Don't Starve lists its libraries in its credits. Borrowed: the text files' content, on a page, since a link needs a network and this game is played without one.

**D1. By licence, not by thing.** The engine names about a hundred things under nineteen licences. A list with a row for each thing is a long way to scroll for a page few people open; by licence it is some twenty rows, and each text begins with everything it is for and whose it is. What is under two licences, or a choice of two, is in both.

**D2. What the engine does not say.** The names in the phone's own program were read out of the package (`classes.dex` holds `androidx`, `kotlin` and `kotlinx.coroutines`, one class of Guava and the notes of JSpecify; beside the engine stands `libc++_shared.so`). All of them are under Apache 2.0, which the engine's list already has in full. They are written by hand, and a new Godot is a reason to read the package again.

**D3. Paragraphs, not lines.** The texts are broken for a terminal of 80 letters. The page joins each paragraph again, as the credits do with Godot's own; a test compares every word.

**Solo.** Nothing here needs anybody else or a network; the test reads one with a finger, alone.
