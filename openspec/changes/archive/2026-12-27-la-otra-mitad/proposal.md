## Why

The other half of the older rules, some 1,400 of them, was read against the game: the islands, the people, the endings, the libreta, the HUD, the menus, the art and the phone. 134 did not match. In 120 the game does what a later change decided and the rule was left behind; those are corrected in the standing specs. In the rest the rule was right:

- The menu of a run alone stops the whole game, and with it the two things that should not stop: the mouse's pointer, which had rested away and did not come back over the menu, and F11.
- The first aid that spills out of the suitcase wore a red cross, an emblem protected by law. Every icon had its green one.
- Ramón's lent traps could be sold, to Ramón himself among others, before his favour was done.
- The yacht club's locked shed had the lamp and the shadow of somebody at home.
- With the nearest player swimming, a companion brought their gift to nobody, though a friend stood on the sand beside it.
- El Chino has the last word of *Todos*, but whoever the party had helped on the way spoke after him.
- A guest who read the cross that waited for the host lost the one that waited for them, in a run of their own.
- For whoever gave B to interact, a window's foot said that B closes, and B chooses.
- On a phone, the back button of the glass was not there over the name, the *oficio* and the question that open over the title.
- No fire could be lit on the buoy's steel, where the tide puts them out one by one.
- The three people of the sunk tour boat never stood on the sand: their data named the deep sea in its place.
- The storm key's wreck field and its driftwood, which lie "to windward" in the place's own card, could turn up beside the landing.

## What Changes

All of the above does what its rule says. No number changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: "The game's own pointer", "Display scaling".
- `inventory-hud`: "B closes the windows of a run".
- `endings-progression`: "Companions in the ending".
- `crafting-inventory`: "Ground craft".
- `art-pass`: "No protected emblem on an item".
- `island-generation`: "Storm key contents".

The traps, the shed, the gift, the cross, the phone's back button and the tour boat's people were already said as they are now.

## Impact

- Code: `GamePointer`, a small node `WindowKeys` in the shell, `EndingScene.slot_lines`, `AnimoPlaces`, `InputLabels.close_label`, `TouchControls`, `CompanionKeeper`, and a placement for the generator, the windward beach, that `DuneKeyPainter` marks and `PoiPlacer` reads. The rest is data: a recipe, four people, an item and a place. One picture is painted again.
- The storm key of a seed is another one from now on: the same ground, with its wreck field and what is placed after it elsewhere. A run kept on that island from before finds it so. No other island moves.
- Nothing new is sent. The host decides the gift, the fire and the island; the rest each peer does on its own screen.
- One player and four alike, but for the gift and the guest's cross, which need a second one.
