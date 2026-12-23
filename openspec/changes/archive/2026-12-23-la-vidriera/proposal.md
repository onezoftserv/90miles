# la-vidriera

## Why

To put v1 in front of players the game needs a page: a trailer, screenshots, a cover and a text that says what it is. The art and the sound are being redone right now, so pictures made by hand today would be old next week.

## What Changes

- `tools/page/page.py` films the running game and writes the trailer (Spanish and English), the screenshots and the cover in each size, with one command. What is shown, in which order and with which words is data, in `tools/page/cut.json`.
- `game/tests/manual/vidriera_tomas.gd` holds the scenes it films: the real shell, set up and played by intents, one function a scene.
- `game/tests/manual/vidriera_papel.gd` paints the captions and the cover out of the game's own theme and title.
- `docs/release/` has the page's text in both languages, where to release, and what is left to do before it.

## Impact

- Specs: `release-page` (new).
- Nothing in the game changes, and nothing here ships in a build.
- Not done: nothing is published and no account is opened; those are the owner's. The final pictures are taken when the art pass ends, with the same command.
