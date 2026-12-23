## Context

`la-portada` (drawings pass) painted Havana at sundown behind the title and every menu, with the horizon at y 160 and the sun near x 461. `letra-propia` gave the game its two fonts, and a key in brackets a cap. The menus are paper on the title and dark in a run, from the same scenes (`MenuLook`).

## Reference games

- **Shattered Pixel Dungeon**: `scenes/TitleScene.java` draws its name as a picture (`BannerSprites`) and puts an icon on every button (`btnPlay.icon(Icons.get(Icons.ENTER))`), with the big ways to play over smaller buttons in two columns. Borrowed: all three. Rejected: its animated fireballs, since our sea already moves. `windows/WndSettings.java` separates its groups with one-pixel lines (`ColorBlock`) and shows a level on a track with ticks (`ui/OptionSlider.java`). Borrowed: the lines, and a level that is seen. Rejected: dragging; the two buttons work the same with a mouse, the arrows, a gamepad and a finger.
- **Brogue CE**: `MainMenu.c` (`getNextGameButtonPos`, `initializeFlyoutMenu`) opens what belongs to a button level with that button. Borrowed for the panel that explains the focused one.
- **DCSS**: `outer-menu.cc` gives each button a description that shows as it takes the focus, and `startup.cc` (`_construct_game_modes_menu`) a tile before its words. `command.cc` (`_add_formatted_keyhelp`) lists commands in columns with the key in its own colour. Borrowed: the picture before the words, and keys that do not look like words.
- **Don't Starve Together** (wiki page "Controls"): one table with what each thing does and its key and its gamepad button side by side. The Controles card was already that; borrowed again for the settings, where a choice now stands beside its name.

## Decisions

1. **The logo is drawn by a script**, like the rest of the kit, from bars and rounds at the screen's own pixels: no font and no outside pack, so nobody's licence. Its light comes from the sundown (cream, yellow, orange, pink from the top) and it has the 2 px dark line that keeps it whole over sky, cloud or a cover's picture. It is 320x82 and says the same in both languages.
2. **Pictures of 11x11**, one step over the HUD's 7x7: a button has 21 px. Each has the dark outline and a shape of its own, so it is told apart without its colours (a test compares the shapes).
3. **Two sizes of button by their place, not by their letters.** What starts a game is the whole width; the rest is half of it. The order stays, so the focus walks the same way, and the four at the bottom name their neighbours, or "right" of Ajustes would jump up to Recuerdos.
4. **The hint moves.** Its top is the focused button's, up to y 344 where the version stands, and it is 156 px wide, which ends 9 px before the raft.
5. **One width for Ajustes**, 288 px, on paper and dark. Its height is its rows'.
6. **Cells, not a bar.** The volume goes in tens, so ten cells are exact.
7. **The volume's number moves to the row's end**, so the two buttons hold the cells between them.
8. **`shown` keeps plain words.** The Controles card's rows are read by tests and by the shell in plain words; the caps are only how it writes them.
9. **A menu's dark window is `HudWindow`**: the HUD's window with the paper's room inside. The HUD's own windows keep their 4 px.

## Risks

- The phone version puts its own layer over these screens: every button keeps its node name and unique name, and the new containers have unique names.
- A new button of the title or the run menu needs a picture: the tests name the one that has none.
