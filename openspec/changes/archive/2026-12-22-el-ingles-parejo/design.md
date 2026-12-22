## Context

A data text is a pair of fields (`desc_es`, `desc_en`) or a pair in a table; menu strings are keyed by their Spanish in the catalog. A whole label found in the catalog translates by itself; a line that script formats has to go through `Habla.t` before its values go in, and that is where Spanish leaked.

## Decisions

- **"Cay", never "key", for an island of the run.** Both are English for *cayo*, but the game also has car keys, a key under the flowerpot and keys to press. The real places keep their names: Key West, the Florida Keys.
- **US spelling**, because the crossing ends in Florida and the story's English speakers are there.
- **Slang stays, once.** *Guagua*, *resolver*, *libreta*, *la lucha*, *vieja* stay in Spanish as CLAUDE.md asks. A Spanish word that is not slang and only confuses (*cola* for a line) is translated. Titles of the endings stay Spanish: they are names.
- **"The libreta"**, not "The notebook", in the menu, the prompts and the page's head: one thing, one name, and the word is one a player learns in the first minute.
- **A line that does not fit is shortened, not shrunk.** The crossing draws two rows of 40 glyphs and drops a third. The alternative, paging as the island's row does, would hold a warning back while the cutter closes in.
- **The oficio window grows both ways** instead of getting a scroll: its longest text fits once the box is centred on its own size.
- **The test holds patterns, not a dictionary.** A spell checker would need a list of every name and slang word; the patterns are the mistakes actually found. A new line that breaks one fails with the file and the rule.

## Reference games

Read for `ingles-que-falta` and still the right comparison. Shattered Pixel Dungeon keeps each language in its own property files behind keys (`messages/Messages.java`) and leaves consistency to its translators; borrowed: a text is looked up whole, then formatted. Brogue CE and DCSS (the text database in `dat/descript/`) are English only, each written to one voice; borrowed: a short, dry item description, in the same person throughout. Don't Starve Together (wiki: "Characters" and the character quote pages) gives each character their own way of speaking while the interface keeps one voice; borrowed: slang belongs to who speaks, and labels stay plain. No text was taken from any of them.

## Risks

- A thread working in parallel may add a line with "key" or "queue": the test names it, and the fix is one word.
- Contractions in descriptions read more casual than the first pass. Official notices keep formal English, as the Spanish does.
