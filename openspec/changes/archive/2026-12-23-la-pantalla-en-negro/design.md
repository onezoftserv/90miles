# Design

**Reference games.** None of them says anything of this: Shattered Pixel Dungeon stands on another engine (libGDX), whose own surface view still waits for its thread.

**What happens**, read in the engine's own library (`GLSurfaceView$GLThread.guardedRun` in `android_source.zip`) and in the threads' stacks of the phone that hung:

1. The game leaves. Android takes the surface away: `surfaceDestroyed` writes `mHasSurface = false` and does not wait.
2. The game is back. Android makes another: `surfaceCreated` writes `mHasSurface = true` and does not wait either.
3. The thread ends the picture it was at since before the first of them, on the old surface. Android says "BufferQueue has been abandoned", and the thread writes `mSurfaceIsBad = true`.
4. It looks at its surface. There is one, so it never does what it does when there is none, which is the only place where `mSurfaceIsBad` goes back to false. `readyToDraw()` is false from then on, and it waits for ever.

**D1. Mended by what the game can reach.** The cure belongs in the engine. Ours to build would mean our own Android template, for this alone, to carry from version to version. A surface that goes away and comes back in two steps takes the mark off, and any script may ask Android for that.

**D2. "In front again" and not "resumed".** The script runs in the thread that waits, but the thread still does what others leave for it in its queue. `APPLICATION_FOCUS_IN` is one of those; `APPLICATION_RESUMED` is said with the next picture, which never comes.

**D3. Android's thread looks.** `postDelayed` and `setVisibility` belong there anyway. What it reads of the game is one number, how many pictures were drawn.

**D4. Two steps, and the thread's word between them.** Hidden and shown at once would be the fault itself. After hiding, an errand goes to the drawing thread; when it runs, that thread looks at its surface next, and a moment later the view is shown.

**D5. Two seconds.** Longer than any picture but a load. A load mistaken for it costs a moment of black and is safe, because of D4. Four looks, since the thread may draw a picture or two before it loses the surface.

**Not chosen.** Telling the player to leave and come back; drawing shorter pictures while loading, which would be good and would not be enough.

**Solo.** The test in the game has 1 player, with no network.
