# Design

**Reference games.** None of the four says anything here: an icon is the phone's own business. (Shattered Pixel Dungeon has one of these layered icons too; ours is drawn from our own.)

**D1. Drawn from the one icon, by a tool.** The Windows icon stays the only drawing. The tool carries its sky and sea on to 108x108 pixels, completes the sun behind the sail, gives the raft its ends back, and puts the people and the raft on the front layer. Every pixel stays a whole square, four of the phone's to one of ours. When the icon changes, the tool runs again and a test says so until it does.

**D2. What a phone cuts.** Of an Android icon's 108 units, 72 are shown at most and a circle of 66 in every shape. The sail, the sun and both people are inside; the raft's two ends may go in a circle, as in any picture seen through a porthole. A test counts it.

**D3. The first picture.** Android draws it by itself, before the game's program has done anything, so it is a picture and not a scene: the icon, on the phone's own light or dark ground, in the circle Android leaves for it. Then Godot would show its logo; the copy says not to. Godot's licence asks for its text to go with the copy and not for the logo to be shown.

**D4. The ground's colour.** Without a Gradle build, Godot 4.7.2 ignores the colour asked for the first picture (`splash_screen/background_color` changes nothing in the copy), so it is not set here. `screen/background_color` does reach the game, and is what stands behind the picture between the two: the clear colour of the project.

**D5. Outside `assets/art`.** Everything there is drawn by the game, imported, and named by a scene; these are none of the three. They have a folder of their own, `game/assets/phone/`, with its licence file and a `.gdignore`.
