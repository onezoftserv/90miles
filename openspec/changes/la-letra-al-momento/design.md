## Context

The HUD looks each frame whether the size of the letters changed, and lays out its top again (`RunHud._dress`). The notice and the note dressed their label only when a text came to them, but place their window by the size of now.

## Reference games

- **Shattered Pixel Dungeon** (`windows/WndSettings.java`): a change of the interface's size makes the whole scene again. Rejected: here a run goes on behind the menu with friends in it.
- **Brogue CE** (`brogue/IO.c`, `refreshSideBar()`) and **DCSS** (`message.cc`): the text is drawn again from what is kept, at any size. Borrowed: both pieces keep their text, so they write it again.
- **Don't Starve Together** (wiki, "Settings"): the size of the HUD changes at once with what is on it. Borrowed.

## Decisions

- **D1. Written again, not shown again.** Neither its time, its rank nor its pop starts over.
- **D2. The language is left.** A note found in one language stays in it until it goes: the libreta has it in the other.
- **Solo.** The same with one player offline, and the test is of one.
