## Context

A data text is a pair of fields or a pair in a table, and menu strings are keyed by their Spanish. The rules of `el-ingles-parejo` (US spelling, "cay", "fresh water", straight quotes) hold and are not opened again here. Nine readers went through the 4,363 texts beside their Spanish, one of them only for names and one only for lines built in code; every change was then decided by one hand.

## Decisions

- **The item's name wins.** Where a text and an item, creature, vessel or place disagree, the text changes: a player who reads "fuel jug" looks for a jug. The one exception is *trapo*: 28 texts said "rag" and only the item said "Cloth", so the item is now "Rag".
- **A Spanish word stays only if it is slang the player meets often enough to learn** (*asere*, *guagua*, *libreta*, *bodega*, *almendrón*, *balsero*). *Nailon*, *jejenes*, *candela*, *apagón*, *carné* and *monte* are ordinary words, and in English they only hide what the line says.
- **A joke is rewritten, not translated.** "Uno se lo agradece más" is funny as an understatement; "one is more grateful to it" is not. The test for each was whether an English reader would laugh or stop to parse.
- **"Run" for a whole game, "crossing" for one leg of sea.** The menus counted runs and called them crossings.
- **Prompts are fixed in the data**, by writing the name into the prompt's line as the balseros' already does, not by lowering a capital in code: *El Loco* and *El Chino* are names and keep theirs.
- **Floats move sideways only.** Near the top edge a stack of floats would pile up on one row if each were pushed down, and they rise off within a second anyway. A body that is off the picture keeps its floats off it, so no words hang at the edge with nobody under them.
- **The run bot takes a language, and the label watcher is kept.** `tests/manual/label_watch.tscn` plays a whole run in one language and writes down every text the screen drew with what was wrong with it. Two passes over the text had each written this from scratch and thrown it away.

## Reference games

The comparison made for `el-ingles-parejo` still holds. Shattered Pixel Dungeon builds its log lines from a verb with a slot for the name (`messages/Messages.java`) and keeps monster names lower case so they fit in the middle of a sentence; borrowed: a prompt must read as a sentence once the name is in. Brogue CE does the same with an article function (`monsterName` in `Monsters.c`); rejected: articles worked out in code, since our names carry theirs in two languages. DCSS keeps one name per item across its description database (`dat/descript/items.txt`); borrowed: the name on the item is the name in every text. Don't Starve Together (wiki: the character quote pages) lets its characters joke about hunger and the dark instead of complaining; borrowed: trouble is said with a joke. No text was taken from any of them.

## Risks

- Another thread is rewriting heavy lines in both languages at the same time. The ids touched here were sent to it, and on a clash its line is kept.
- The new patterns can stop a line someone else is adding today. The test names the file and the word to use.
