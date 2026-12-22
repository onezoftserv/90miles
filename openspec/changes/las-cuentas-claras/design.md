# Design

## The references

- **Shattered Pixel Dungeon** has a credits scene (`AboutScene`) with one block for each kind of work, the engine and libraries among them, and a link beside each. Borrowed: the game's own line first, the engine named at the end. Rejected: links to press; the screen works with no network and the addresses are plain text.
- **Brogue CE** and **DCSS** ship their credits and licences as text files beside the program (`LICENSE.txt`, `CREDITS.txt`). Borrowed: plain files in the folder, readable without opening the game.
- **Don't Starve Together** gives nothing to borrow here: a studio credits its staff, and this game has one author and must say where each drawing comes from.

## Decisions

- **D1. One source.** `credits.tres` feeds the screen and `CREDITOS.txt` (`ArtCredits.as_text`), so they cannot disagree. `CREDITS.md` and the `License.txt` files stay in the repository, where the tests read them, and leave the zip.
- **D2. What a copy must carry.** The SIL Open Font License asks for its text with the font, and MIT asks for Godot's notice with every copy. CC BY 4.0 asks for the author, the licence's address and whether the work was changed, not for its text. CC0 asks for nothing and is thanked anyway.
- **D3. Godot's licence on the screen too.** The exe can travel without its folder. The full list of the libraries inside Godot stays in the zip; a page for it in the game is a task before Android, where there is no folder.
- **D4. The terms allow passing the zip on.** Games travel hand to hand where the connection is bad, and that is where this one is set. Selling it, changing it and taking its parts stay forbidden, as in `LICENSE`.
- **D5. The AI line sits in the game, not only on the store's page,** in the same words as the page (`docs/release/`).
- **D6. "MIT" is the engine's group.** A pack under MIT would land there too; none ships today, and the test that every pack has a tracked file would fail and say so.
