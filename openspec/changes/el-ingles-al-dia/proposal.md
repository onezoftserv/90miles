## Why

`el-ingles-parejo` put the whole game's English in one voice on the morning of 2026-12-22. By the evening of the same day more than twenty changes had merged and 546 English texts were new or different. Read beside the Spanish, some of the new ones were stiff, several things had two names (the patrol boat was also "the guard's boat", the Fuel drum a "fuel jug", a run a "trip"), and words no English player was ever taught had stayed in Spanish ("nailon", "jejenes", "candela"). A few old lines gave a wrong hint: the wetsuit said that swimming quenches thirst, the GPS asked for a car battery when only the truck's works, and "the last bar" sounded like a place to drink.

The owner asked the same day for dialogue that is not depressing: people who laugh at their problems. Much of the Spanish already jokes, and in English some of those jokes fell flat because they were carried over word for word.

## What Changes

- About 440 English texts corrected: wrong hints, stiff phrases, jokes that did not land, and one name for each thing. Eleven Spanish texts that had the same slip or no longer matched are fixed with them.
- The prompts to talk to the tourist and to the lady of the cay read as sentences in both languages ("Hablar con el turista", "Talk to the tourist").
- The card of a tool that opens padlocks says so.
- The words that float over a player at the edge of the picture move in and are read whole.
- The summary writes the skills that stay by their whole names ("Building 1", where "Bui 1" said nothing).
- The row over the selected item says the risk first when it is too long: "Sometimes poison" over a raw food was cut off, in both languages.
- The test of the shared rules learns the names settled here, so a new line that breaks one fails with its file and the reason.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: "Un solo inglés" also asks for one name per thing, jokes that land and prompts that read as sentences.
- `survival-meters`: the floats over a body stay on the picture.
- `inventory-hud`: the effect line never cuts the harm a use may do.
- `npcs-dialogue`, `libreta`, `creatures-ai`, `island-generation`: requirements that quote a line quote its new English.

## Impact

`game/resources/**/*.tres` (text fields only), `tools/text/en_menus.json` and `game/locale/en.po`, `change_floats.gd` (where a label is drawn), `effect_line.gd` (the order of a line's parts), the tests that quote changed lines, and the run bot, which can now play in English (`--lang=en`) under a watcher that writes down every label (`tests/manual/label_watch.tscn`). Nothing in the simulation changes and nothing new crosses the network. Lines that read too heavy are left to the thread that is lightening them in both languages.
