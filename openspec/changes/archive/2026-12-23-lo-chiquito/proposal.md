## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). After the large windows, the small signs were looked at one by one. These did not do their job:

- A companion's health, thirst and hunger **bars could not be seen at all**: they were painted under the badge's own window.
- "Cambiar teclas" was a wall of wide blue bars with no word over them saying which column was the keyboard's and which the gamepad's.
- The night sky was two flat bands of black and blue, its keys were words in brackets, and the window ended in an empty strip.
- The phantoms a player with no spirit sees were three grey blocks one on another.
- The dog's "¡JAU!" was written in the engine's letters, with nothing behind it, yellow on sand.
- Over an animal one stands still to study there was a small dark bar with a pale fill: it read as the animal's health, and it was drawn over whatever the player was saying.
- A letter with a tail ("Recoger") touched the lower edge of its sign.
- A gain broken over two rows split its own aside: "(+0" on one, "útil)" on the next.

## What Changes

- **A companion's window shows their head**, cut from the figure they walk the island with, and their three bars, shaded as the player's own.
- **"Cambiar teclas" is drawn as the Controles card is**: two headings, a band under every other row, and each key as a key. The one that waits for its new input is down and yellow.
- **The night over the sky window is a night**: darker toward the top, the Milky Way where it truly lies, turning with the stars, and a sea with their glints. The window is as tall as what it holds and its keys are drawn as keys.
- **A phantom is a person**, in three pale tones and with no face to know them by, whose legs come apart before they reach the ground. In the water, a dark head and shoulders.
- **The bark stands on a plate** in the game's own letters.
- **Studying an animal is seen as writing**: a scrap of the libreta over it, and a pencil that writes a line across it, under the speech bubbles.
- **Signs one row tall have a pixel under the tails** of their letters.
- **A row of the HUD never splits a short aside** in brackets, nor starts with the dot between two things.

## Impact

- Specs: `ui-shell`.
- Code: `CompanionBadge` and its tuning, `KeysScreen`, `SkyView` and `SkyPanel`, `AparecidosView` and `AnimoTuning`, `CreatureMood`, `ApuntesKeeper` and its table, `HudStyle.words_of`.
- Art: `key_cap.png`, `key_cap_hover.png`, `key_cap_waiting.png`, `note_scrap.png` and `note_pencil.png` in the window kit; two shaders, `night_sky.gdshader` and `phantom.gdshader`; the caps of "[Cruz]", "[D-pad]", "[Flechas]" and "[Arrows]" in the fonts.
- No rule, number, saved value or message changes, and no text.
