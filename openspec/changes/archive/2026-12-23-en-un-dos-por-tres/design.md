# Design

**Reference games.** Shattered Pixel Dungeon loads a floor on a thread of its own behind a picture with a word that fades in and out (`InterlevelScene.java`, from memory). Borrowed: the picture keeps moving and says something. Rejected: a thread for the whole load, because what is left after the island is building nodes, which Godot does on the main thread only. Brogue CE and DCSS make a level in an instant and need nothing. Don't Starve Together shows a hint while a world is made (from memory); a hint needs time to be read, and this wait is mostly over before that, so the line is only a joke.

**D1. While the title shows.** The kept run's file says which island it is on, its number and the seed, and `IslandSource.prepare` already makes the next landing's island on a thread. The title asks it for two: the first island, on which every run is built before it goes elsewhere, and the run's own. The picture of the title does not feel it: its longest frame meanwhile was 11 ms.

**D2. Ready is as ever.** When the islands are made, "Seguir" goes on in the button's own call, with no line and no flash. Only what is left is waited for.

**D3. The line is up before anything else.** Two pictures are drawn first, so that the line is on the screen, and two after the run is there, because those are its slowest. The line eats every press while it is up. Were it only drawn over the title, an impatient second press on "Seguir" would land on whatever the run opens with.

**D4. Another screen calls it off.** An invitation can take the player to somebody else's lobby while they wait. The line goes at once and nobody goes on.

**D5. Whose island is waited for.** `IslandTravel` waited for every island under way when a run ends, so that no thread outlives it. With the title making one too, leaving a lobby, a failed join or a short new run would have stood still for the kept run's island (5.2 s measured). It now waits for those it asked for.

**D6. Closing.** Godot never finished closing while a thread was still making an island (left for 150 s, then stopped by hand). So the shell waits for it as it goes, but tells the generator that nobody wants the island: it stops at the end of its try, skips the dressing and the painting, and nothing of it is kept. Closing at the worst moment takes a second or two, not eight.

**Not here.** The run's own next island is still waited for in full when a run is left right after a landing, as before.
