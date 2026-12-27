# Design

**Reference games.** Shattered Pixel Dungeon is the only one of the three made for phones; it opens on a dark ground and its title comes up out of it (from memory, the checkout was not at hand). Borrowed: that. Brogue CE, DCSS and our notes on Don't Starve Together say nothing of it.

**D1. Not the title's picture from the first moment.** Since Android 12 the phone draws the start itself, before the program runs, and takes an icon and a colour for it, no picture. So the colour is what the two have in common.

**D2. The colour, written into the template.** Godot 4.7.2 writes `splash_screen/background_color` only when Gradle makes the copy, which is how the store's bundle is made. The other copies come from Godot's ready-made template, whose table of resources names the phone's own ground. `opening.py` writes the colour over that name in a copy of the template, in the same place and as long; Godot then packs and signs as always. Rejected: making every copy with Gradle, which fetches 1 GB and takes minutes more each time. A new Godot that does it by itself makes the tool unnecessary; one whose template is written otherwise stops the build with a sentence that says so.

**D3. The first picture is almost nothing.** The phone takes its icon away when the engine has started, a moment before the first picture of the game's own frame is on the glass (`se-ve-que-abre` puts a small scene on the same blue before it), and a title's first picture is the slowest of all: its shaders are made then. The game's view draws nothing in the first picture, so that moment is as short as it can be; the slow ones are drawn under the blue.

**D4. Out of the blue, in 0.45 seconds.** The bars at the sides of a long screen are already that blue, so only the middle changes. A slow picture counts as a twentieth of a second at most, or the first one after a pause would be the whole of it. Fingers go through to the title from the start.

**D5. The logo Godot could draw in between stays off** (`la-cara-del-telefono`), and so does our own picture there: it would show for the moment between the engine's start and the game's, one jump more. The preset's switch leaves out Godot's logo only: with `desde-que-abre`, whose picture is for computers, the emulated phone's film showed it for a second between the icon and the title. `boot_splash/show_image.mobile` and `boot_splash/bg_color.mobile` say so for a phone.
