# Design

**Reference games.** None of the four says anything here: an icon is the phone's own business. (Shattered Pixel Dungeon has one of these layered icons too; ours is drawn from our own.)

**D1. Drawn from the one icon, by a tool.** The Windows icon stays the only drawing. Its painter (`app_icon.py`) draws it in two layers, the sky with the sun and the sea, and what floats on it, and the tool takes those: the sky and the sea carried on to 108x108 pixels, and the raft, its balsero and the fin in front. The icon of one colour is that front layer with its lines and the 90 left open. Every pixel stays a whole square, four of the phone's to one of ours. When the icon changes, the tool runs again and a test says so until it does.

**D2. What a phone cuts.** Of an Android icon's 108 units, 72 are shown at most and a circle of 66 in every shape. The sail, the sun and the balsero are inside; a corner of the raft and of the fin may go in a circle, as in any picture seen through a porthole. A test counts it.

**D3. The first picture.** Android draws it by itself, before the game's program has done anything, so it is a picture and not a scene: the icon, on the phone's own light or dark ground, in the circle Android leaves for it. Then Godot would show its logo; the copy says not to. Godot's licence asks for its text to go with the copy and not for the logo to be shown.

**D4. The ground's colour.** Without a Gradle build, Godot 4.7.2 ignores the colour asked for the first picture (`splash_screen/background_color` changes nothing in the copy), so it is not set here. `screen/background_color` does reach the game, and is what stands behind the picture between the two: the clear colour of the project.

**D5. Outside `assets/art`.** Everything there is drawn by the game, imported, and named by a scene; these are none of the three. They have a folder of their own, `game/assets/phone/`, with its licence file and a `.gdignore`.
