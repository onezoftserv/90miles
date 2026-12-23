## Context

`Label.clip_text` cuts at the label's own rectangle. The small font stands 8 px over its line, a small letter's accent 9 and a capital's 10, and a key's cap one row over the letters, so every label that clipped lost them. Nobody had seen it since the letters were drawn by hand (`letra-propia`). The other faults have a cause each, and most are where two finished pieces meet.

## Reference games

- **Shattered Pixel Dungeon**: `ui/StyledButton.java` (`enable`) fades a closed button's words and icon to 0.3. Borrowed: that a closed choice looks closed before it is pressed. Rejected: fading the words, which `las-paginas-claras` had already undone here; the plate goes pale and the words stay. `ui/CharHealthIndicator.java` hides the bar over a figure that is whole, as our name tags do; `scenes/GameScene.java` (`layoutTags`) sets each tag of the edge over the one before it. Borrowed: one sign is asked where the other ended.
- **Brogue CE**: `IO.c` (`printTextBox`, `wrapText`) makes a box wider until its words fit the screen, and shades what is under it. Rejected: the shading alone; a menu's half words round a window read as a fault.
- **DCSS**: `ui.cc` (`Text::wrap_text_to_size`) wraps by the room there is and ends a text that does not fit in "..". Borrowed: a cut says that it is one, by its last word. Rejected: rows filled to the end, which is what leaves one word alone.
- **Don't Starve Together** (wiki page "Map", by our notes in `docs/REFERENCE_DST.md`): a map that clears as it is walked, with an icon for what matters. Ours has had that since `las-paginas`. What it does where two icons meet its page does not say, so the bench that steps out from under the hut is our own.

## Decisions

1. **`OVERRUN_TRIM_CHAR` in place of `clip_text`.** It keeps a label's least width at nothing, so no window grows, and still cuts a word that is too long at the side, but the marks over the line are drawn. No rectangle moved for it.
2. **`HudStyle.keep_rows(label)` works at the label, not at the text.** The words stay as they are (what is read aloud, what tests compare, what a phone's reader says). Before it is drawn the label measures its own rows, and if the last one is under a quarter of the width it takes a little off the side, four pixels at a time. A text whose last row is long enough is left alone, so most windows are as they were.
3. **A window over a menu hides, and only dims what is a page.** `MenuLook.hold_behind` hides the panel under the window as well as holding its buttons. The oficio window hides the title's logo and buttons. Dimming is left for the sea behind.
4. **Opaque only in the menus.** The windows of the HUD keep their 94%: they lie over the island, and seeing a little of it is what they are for. Behind a run's menu there is another window, and what showed through was its heading.
5. **Who gives way.** A paper lies over the small pieces of the top, so the piece goes whole, and the compass goes on turning unseen (it rattles once, not again when a note is closed). A window that opens over the left column takes the chip and the badge it would cut, and their places stay, or the next badge would move up into the cut. A friend's name goes under a prompt or a plate, strip and all; it is asked in the HUD's pixels, through the prompt's own map, as a bubble does. A plate has the names and this player's figure in a list apart (`spare`): it keeps off them only while there is a side free of windows and bubbles, or it would end more often over everything.
6. **On the map only a bench and a sign step aside.** A raft, a shelter and a bed are where they are; the two small ones move sideways, as little as gets them clear, and stay where they are when nothing covers them.
7. **The dominoes' window is asked for by name.** The overlay hangs from the shell, out of the session, so it could not be in the HUD's group of outside windows; it has a group of its own and says whose it is.

8. **The export carries the text server's data** (`internationalization/locale/include_text_server_data`, 5 MB). Without it the engine has no line-break rules outside the editor: it breaks at any space, the no-break space too, and never after "/" or "-". So the game people download broke its rows at other places than the one that is tested and photographed. Seen with the release template and a project of one label: "0/3 Soga" broken with the option off, whole with it on, and the other rows then as in the editor. Rejected: joining a count to its thing by hand in the code, which would mend one text of hundreds.
9. **A finger's window may be 228 px tall** (it was 226): the clear pixel over and under the rule in large letters took two, and the eight choices of the trader who sells most were left with 16 px each in place of 17.

## Risks

- A label that keeps its rows measures itself again when its words, its font or its width change, which is once a window. It remembers what it measured last, so a frame where nothing changed costs a comparison.
- `panel_rects()` now reaches two pixels under a thin row (what is drawn of it, and a clear one). What stands under one moves down by as much.
