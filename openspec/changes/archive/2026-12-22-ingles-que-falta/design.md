## Context

Menu strings are keyed by their Spanish text in the catalog; Godot translates a Label whose whole text has an entry, and a formatted line has to be looked up before its values go in.

## Decisions

- **Meters get English names.** "Sed" and "Ánimo" are the two words a player must understand to live, so they are not slang to keep. Names of places in the menu ("Recuerdos", "Libreta") stay, as decided when English was added.
- **"Load" and not a smaller font**: six letters fit where "Peso" does.
- **The test lists the constants** by class rather than guessing which script strings are shown: a guess needs a skip list as long as the strings.

## Reference games

Shattered Pixel Dungeon keeps every shown string in per-language property files and its code only holds keys (`messages/Messages.java`), so a missing word shows as a key; ours keeps the Spanish as the key, which reads well and hides a gap, hence the wider check. Brogue CE and DCSS (database text files in `dat/descript/`) have nothing to add for menus. Don't Starve Together (wiki, "Don't Starve Together" languages) keeps meters as icons with no words: rejected, our meters show the word because a newcomer reads it once and knows it.

## Risks

The host sends ids, not finished text, so each peer builds these lines in its own language (checked in two co-op runs, one host in each language).
