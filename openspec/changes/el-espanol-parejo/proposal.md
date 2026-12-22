## Why

The Spanish is the game's own voice and it reads well, but it grew line by line and some of it disagrees with the rest. The same spoken word was written two ways ("pesca'o" in one file, "pescao" in the next), the squall had three names (turbonada, turbión, chubasco), and the island a goal names ("el cayo del ciclón") was not the name on the map ("el cayo de la tormenta"). A few lines contradicted the game: the sail said one stick and takes two, the Gulf Stream called itself the fastest way when two others are faster, and Tomás's knees were younger than he is.

## What Changes

- About 180 Spanish texts corrected after reading all of them (some 3,500), and the English of the few whose meaning changed.
- One spelling for a dropped d, without an apostrophe: *mojao, podrío, mojá, al lao*.
- One name for each thing: *la turbonada*, *el ciclón* and *el cayo de la tormenta*, *el mechón*, *los espejuelos*, *el radio*, *el pulóver*, *las uvas caleta*.
- Speech inside a text goes in «».
- The prompts read whole: "Trepar la mata de coco", "Apagar la fogata", "Falta una soga pa'l pozo".
- A test reads every Spanish text for these rules, and every recipe's words against the materials it takes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a requirement for one Spanish across the game; the well's and the grab's prompts.
- `inventory-hud`, `coop-networking`, `island-generation`, `journey`, `npcs-dialogue`, `secret-cay`, `survival-meters`: requirements that quote a line quote its new words.

## Impact

`game/resources/**/*.tres` (text fields only) and the tests that quote changed lines. Nothing in the simulation changes and nothing new crosses the network.
