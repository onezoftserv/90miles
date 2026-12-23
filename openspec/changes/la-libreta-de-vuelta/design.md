## Context

`LibretaEnding` plays over the hidden summary: the ending's scene as a caption on its picture, then the libreta's entries on a centred card that grew with each. `las-paginas` drew the libreta as an open notebook (`libreta_open.png`), and `la-vitrina` gave the pages of Recuerdos photos held by their corners (`SightPicture`, `PhotoMount`).

## Reference games

- **Shattered Pixel Dungeon**: `scenes/AmuletScene.java` ends a won run on one picture and one text. Borrowed: the end has a picture of its own. Rejected: one text for everybody; ours is this run's own days.
- **Brogue CE**: `RogueMain.c` (`victory`) lists what was carried out, row by row, over a cleared screen. Borrowed: the end reads the run back in order. Rejected: the list's sums; the summary does that afterwards.
- **DCSS**: `chardump.cc` writes the run to a file with its notes by turn and place. Borrowed: the notes under their day and place. Rejected: a file; it is read where it happened.
- **Don't Starve Together** (wiki page "Scrapbook"): what was met is kept as pictures pasted on a page. Borrowed: a picture pasted beside the writing. Rejected: collecting it here; Recuerdos has the album.

## Decisions

1. **The same notebook**, not one like it: the same art, title and letters as the page the run menu opens.
2. **The landing always begins a leaf.** The days on one side and the shore on the other is the whole game on one spread. When the days have filled more than a leaf, it turns, so the photo, the line and the promise's answer are never apart.
3. **The photo is the ending's own picture**, still there under the shade: the card shows a part of the same view (`AtlasTexture` on its texture). It holds this party, in their clothes, with who arrived with them, and costs nothing to draw.
4. **Heights are measured as each entry is written** (a label knows its height once it knows its width), so the leaf an entry goes on does not wait for a frame, and any size of letter works, the phone's too.
5. **A leaf turned is gone.** Nothing is lost: the summary lists the libreta next, and the run's profile keeps its last line.

## Risks

- A photo of four players and three companions: every ending's spots fit in it (`test_la_libreta_de_vuelta`).
