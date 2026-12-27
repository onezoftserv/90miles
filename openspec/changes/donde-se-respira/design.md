## Context

`RouteWords.pages_of` cuts a line into as few pages as hold it, about as long as each other, and prefers the end of a sentence up to 40 glyphs off an even cut (`lo-que-se-lee-entero`). The hints were written and looked at with the normal letters, where most of them have such an end. With large letters (`mas-letra-chiquita`) a page holds less, so there are more cuts and fewer ends to choose from.

## Goals / Non-Goals

**Goals:** no page stops between two words that belong together when there is a better place near.

**Non-Goals:** the words of the hints, the number of pages, the time of each.

## Decisions

1. **Sentence ends keep the first choice, alone.** The cut is looked for as before; only when it falls inside a sentence is it looked for again with the smaller stops counted. If all were weighed together, a colon near the middle took the place of a full stop a little farther, and hints that were cut well came out worse.
2. **Two strengths:** a semicolon or a colon up to 40 glyphs off an even cut, as the end of a sentence; a comma, an ellipsis or a closing bracket up to 30, for a comma is often only the middle of a list. A page that would begin with a bracket is put off: what is inside belongs to the words before it.
3. **A rule, and not new words.** Thirteen of the hints were cut badly in one language or the other. Rewording them would mend those, and the next one written would be cut the same way.

Reference games:
- Shattered Pixel Dungeon: `RenderedTextBlock.layout` (`ui/RenderedTextBlock.java`) breaks at any space and lets a window grow; it has no pages. Rejected: the row is two rows high.
- Brogue CE: `wrapText` and `splitLines` (`src/brogue/IO.c`) break at spaces by width alone. Same limit as ours before this.
- DCSS: `linebreak_string` (used from `crawl-ref/source/output.cc`) breaks at spaces, and messages that belong together are sent as separate ones by whoever writes them. Borrowed the idea that the break belongs to the sense, done here by the marks already in the text.
- Don't Starve Together (wiki page "Characters"): each line said is short enough for one look. Our hints say more, so they need pages.

## Risks / Trade-offs

- Pages come out a little less even. Each still fits two rows and stays as long as it takes to read.
