# Design

**Reference games.** Shattered Pixel Dungeon opens in a moment, for it has a tenth of our code, and hides nothing. Don't Starve Together shows a loading screen with a turning mark and one line of humour, by our own memory of it. Borrowed: that something moves, and the line. Brogue CE and DCSS are no help here.

**D1. What the time goes into.** 5.5 to 6 seconds in a release copy on the test machine, nearly all of it reading and preparing 1,050 scripts, which name each other in one knot. No script stands out, so there is nothing to make faster without breaking the knot apart. Rejected: loading half of the game later, which means giving up the types that `CLAUDE.md` asks for wherever two halves meet.

**D2. Where the knot began.** Godot makes the autoloads ready before it draws anything, and GDScript prepares every class that a script names. `NetBackendTable` named `HudText` for `pick`, five lines long, and `HudText` names the island. That alone brought 995 scripts. `WeatherManager._ready` read the weathers, whose overlays name the island too. Without the two, the autoloads bring 84 scripts, and `test_se_ve_que_abre` walks the names to keep it so. It says which script leads to the heavy one.

**D2b. The order matters, so a computer keeps its own.** The scripts and the scenes they preload form a ring, and Godot leaves an empty scene behind where the ring is entered at an unlucky place, without a word until somebody makes one. With light autoloads the first script to be read is whichever comes first, and `test_bota_algo_solo`, run by itself, got an empty first island. So on a computer `NetManager` reads the ring from where it always began, and a phone always enters it by its own frame, on one thread. `WholeScenes` looks at every scene a script holds, and `test_se_ve_que_abre` asks it for both orders, the phone's in a program of its own (`--as-phone`).

**D3. Another thread, not a bar that lies.** `ResourceLoader.load_threaded_request` prepares the scripts away from the pictures: at 60 pictures a second the longest one took 19 ms. Godot does not say how far it is, since the knot is one piece to it, so the small raft goes by time: nine tenths of the way in what it took the last time, and slower for ever after that. The first time it guesses 12 seconds.

**D4. The same raft in the same place.** Android draws its start with our icon, 144 of its units wide, in the middle. The door draws the game's own `app_icon.png` at that size and place, so between the two nothing jumps. After it comes what was there before: the blue alone for a moment, and the title out of it (`sin-un-salto`).

**D5. The door asks for 30 pictures a second** and draws again only when the raft bobs. The rest of the processor is for the game.

**D6. "Back" does nothing at the door.** Godot cannot close while the other thread is at it. Home leaves as always.

**Solo.** It is the same alone and with friends: nobody has joined anything yet.
