## Context

`RecuerdosScreen` builds its rows as plain buttons, and many tests and the phone's version find them by where they are: the children of `List`, `Boosts` and `Endings`, their `icon` as the check box, their theme variation as "closed or not". The page has 576×328 pixels and is full in English with a boost in focus.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndJournal.java` (`CatalogTab`) shows every item, creature, plant and trap there is; one never seen has its own picture with no light in it (`sprite.lightness(0f)`), and a press on it says how to find it. Borrowed: the dark shape as the promise of a thing. `ui/BadgesGrid.java` dims a locked badge (`icon.brightness(0.4f)`) instead: rejected, half-lit pictures read as disabled buttons on our paper.
- **Brogue CE**: `IO.c` (`displayFeatsScreen`) lists its feats by name with "+" or "-" and a colour, and `printDiscoveriesScreen` counts what is left. We had that much; it is what this change replaces.
- **DCSS**: `hiscores.cc` (`UIHiscoresMenu`) is rows of words whose focused row is told in full above the list. Borrowed already by the page: the list says what, the side says the rest. Rejected: one picture for the whole screen and none for its rows.
- **Don't Starve Together** (wiki page "Scrapbook"): an entry learned only from a lost page is in black and white, with its facts missing, until the player looks at the thing itself; an open one has its picture at the left and its facts beside it. Borrowed: a picture without its colours for what one only knows of.

## Decisions

1. **The picture goes inside the button** (`RowPicture`), not beside it. The row stays one button, so a click, a finger, the focus and every test find it as before. The words' place is the button's own left margin, made wider on copies of the looks its theme gives it now, and again whenever its theme or its variation changes.
2. **A cell of 22×16 is a whole scene**: sky, water and what stands on them, so that eighteen rows differ at a glance and none needs an outline. The storm key is under rain and the dark lighthouse at night, because that is how one remembers them.
3. **Not seen is the same drawing in three dark blues.** The tool makes it from the drawing: whatever differs from the bare sky and sea is shape. It shows that a tower or a ship is out there and names nothing, which the words' rule ("What has been seen") asks. An ending gets no shape: its spec wants an empty page.
4. **One resource says which picture is whose** (`VitrinaArt`), by the ids that the journey, the routes and the profile already use. A new cay without a picture shows the empty place, and a test says which column is missing.
5. **What stands after words is a child of the label** (`AfterWords`) and finds the end of the first row each time the label is drawn. The labels keep their text, so the phone's layout and the tests that read them do not change. With no room, it hides.
6. **The case takes 46 px of the column.** The rows of the page gave 2 px each between them, and the first column 4 px, which also made the three sides the same width: they differed by 4.

## Risks

- `RowPicture` copies five style boxes a row: 45 rows at the most, made when the page opens.
