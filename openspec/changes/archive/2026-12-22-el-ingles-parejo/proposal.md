## Why

The English was written in one pass on 2026-12-13 and then grew line by line with every change since, each in its own voice. Read together, thousands of lines disagreed: an island was a "cay" or a "key", people stood in a "queue", a "line" or a "cola", spelling was British in one file and American in the next, and a fair number of lines were word-for-word Spanish ("you look like other people"). Some screens still showed Spanish to an English player (the logbook in Recuerdos, the credits, a guard's bark), the oficio window ran off the screen with an English description, and a few warnings on the crossing lost their last row, two of them in Spanish.

## What Changes

- About 580 English texts corrected: wrong meanings, stiff phrases, spelling, quotes, and one name for each thing.
- Recuerdos, its logbook, the credits and the dog's bark read in English.
- The oficio window grows from its middle and stays on the view.
- The warnings of the American plane and cutter, the waterspout, the sargassum and the smugglers fit their two rows in both languages.
- A test reads every English text for the shared rules, and every Spanish text for a missing translation.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a requirement for one English across the game.
- `journey`, `escape-routes`, `npcs-dialogue`, `crafting-inventory`: scenarios that quote a line now quote its new English.

## Impact

`game/resources/**/*.tres` (text fields only), `tools/text/en_menus.json` and `game/locale/en.po`, `recuerdos_screen.gd`, `credits_screen.gd`, `art_credit.gd`, `oficio_screen.tscn`, `creature_mood.gd`, `boss_bar.gd`, `crossing.gd`, and the tests that quote changed lines. Text and layout only: nothing in the simulation changes, and nothing new crosses the network. The tutorial's wording is left to the thread that is rewriting it.
