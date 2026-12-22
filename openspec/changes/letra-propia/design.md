## Context

Everything the HUD and the menus write uses one theme (`game_theme.tres`): Press Start 2P at 8 px, and Pixelify Sans at 16 and 32 through `menu_font.tres`. About twenty scripts worked out what fits by counting letters times 8. The view is 640x360 at a whole-number scale and stays so (agreed for the whole art pass), so a smaller body size than 8 px is not on the table; narrower letters are.

## Reference games

- **Shattered Pixel Dungeon**: `scenes/PixelScene.java` loads a pixel font as a strip of pictures (`pixelFont`, `BitmapText.Font.colorMarked`) for the numbers over the world and draws sentences with a second, rendered font (`renderTextBlock`). `noosa/BitmapText.java` (`measure`) adds up each letter's own width. Borrowed: letters with their own widths, measured, never counted. Rejected: two unlike styles of letter on one screen; ours are one hand at two sizes.
- **Brogue CE**: `IO.c` (`strLenWithoutEscapes`, `printTextBox`) lays every text on a grid of equal cells and pads by counting letters. It is what this game did; rejected, for the room it costs.
- **DCSS**: `fontwrapper-ft.cc` (`string_width`, `split`) measures a sentence in pixels before it breaks it and ends one that is too long in dots. Borrowed: one place that measures, breaks and cuts (`HudStyle`), used by every window.
- **Don't Starve Together** (wiki pages "Controls", "Controls/Gamepad"): the prompt over a thing shows the button to press as a picture beside the verb. Borrowed: a key is drawn as a key. Rejected: a picture for each button of each gamepad; the names the player's own gamepad prints already come from `InputLabels`, so the cap is drawn round the name.

## Decisions

1. **Fonts, not pictures of text.** The letters are drawn as rows of `#` in `tools/art/letters/chica.txt` and `grande.txt` and a small tool writes TrueType files whose every pixel is a square, imported with no smoothing. Godot then wraps, measures and scales them as any font, and a new letter is a few lines of text in a diff. The tool uses the standard library alone and writes the same bytes each time; a test holds the files in the game equal to what the drawings make.
2. **The box of the old font.** Both fonts keep Press Start 2P's height, baseline and line height at 8 and 16 px, so no window moves in this change. Windows that can now be smaller are the next changes of the pass.
3. **Shapes.** Small: one-pixel strokes, capitals 7 high, small letters 5. Big: capitals 10 high, drawn thin and painted once more a pixel to the right, so strokes are two wide. Digits are all as wide, so a counter does not dance. "I", "l" and "1", and "O" and "0", are unlike each other.
4. **Accents** are put together from a letter and a mark. A capital gives up one row under its accent, so it does not touch the row above.
5. **Keys** ("[E]", "[Cruz ↑]") are ligatures: the text stays as it was, in the scripts, the translations and the tests, and the font draws one key cap for it, the name cut out of a plate in the text's own colour. The names are listed in `teclas.txt`; one that is not there shows between brackets as before. An "Ñ" or a "Ç" has no cap, because the names lose their marks in one.
6. **Measured, not counted.** `HudStyle.text_px`, `wrap` and `cut` for the windows that are always small, `Letra.width_px`, `wrap` and `cut` for those that grow with "Letra grande". `GLYPH_PX` is gone, so nothing can count again. A bracketed key is one word when a row is broken.
7. **Large text** is the same drawing at twice the grid's size, about half as wide again as the small one, so a line may break sooner; the windows that grow already do.
8. Times to read stay by letters: they are about reading, not about room.

## Risks

- A window whose number of rows changes: every shipped item, recipe, set piece, crossing line, call, objective and prompt is measured in both languages and both sizes by tests that were there and now measure pixels.
- A letter the fonts lack: a test reads every text of the content, the scenes and the English, and fails on one.
