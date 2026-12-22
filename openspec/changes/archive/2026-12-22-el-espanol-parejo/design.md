## Context

CLAUDE.md asks for Cuban speech with its contractions (pa', na', to', 'tá) in everything but official notices, slogans and menus. It does not say how to write the other dropped sound, the d of *mojado*. Both ways were in use, about evenly by word and mostly without the mark in the HUD ("Mojao", "Picao", "Hundío").

## Decisions

- **-ao, -ío, -á, with no apostrophe.** The words stay readable, the status words already did it, and an apostrophe inside a word ("pinta'o") breaks oddly in a pixel font. *To'* and *to'a* keep theirs, because "toa" reads as another word, and so do *pa'*, *na'* and *'tá*, which CLAUDE.md writes that way. *Podridas* stays whole where "podrías" would read as a verb.
- **La turbonada, everywhere.** It is the weather's name on the libreta and the word a player learns at the first island. *Turbión* and *chubasco* were the same squall seen from the hat and from the raft. *Aguacero* stays for plain rain, which is what fills a cup.
- **The island's name is the map's name.** A goal that says "llega al cayo del ciclón" sends the player looking for an island that is not there.
- **A prompt is a sentence.** The verb and its target are two texts drawn as one line, so the target carries its article.
- **What the game does wins.** Where words and data disagreed, the words changed: the sail takes two sticks, the Gulf Stream (40 to 50 s) is behind the board (30 to 40 s) and the almendrón (32 to 40 s), and an eighty-year-old handed a rifle at eighteen in 1962 was born in 1944.
- **Voices stay.** Caridad keeps her whole words, the guards and the notices their official Spanish, Gary his mistakes. The clean speech variants changed with their lines.
- **The test holds patterns, not a dictionary**, as `el-ingles-parejo` does: the mistakes actually found, each with its reason. A recipe's counts are checked against its data.

## Reference games

Shattered Pixel Dungeon ships its Spanish as one of many translations in property files (`messages/Messages.java`), kept consistent by its translators; borrowed: one term for a thing wherever it is mentioned. Brogue CE writes its item table (`src/brogue/GlobalsBrogue.c`) and DCSS its text database (`dat/descript/`) in one English voice; borrowed: the description states what the item does and is corrected when the rule changes. Don't Starve Together (wiki: "Characters") lets each character name things their own way; rejected for the HUD and the item cards, where two names for one squall only confuse, and kept for the people who talk. No text was taken from any of them.

## Risks

- A thread working in parallel may add a line with "chubasco" or "pesca'o": the test names the file and the rule, and the fix is one word.
