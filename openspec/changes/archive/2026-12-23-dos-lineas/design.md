# Design

- **Who moves.** The line about resting already steps down under every window of the HUD, so it cannot be one of them (`RunHud.panel_rects`): it would run from itself. The prompt has its own list now, `prompt_avoid_rects`: those windows and that line.
- **The bubble** takes the prompt's list, as it always did. That it also keeps clear of a prompt under the player came to the game first with `dos-a-la-vez` (`SpeechBubble._stand`); this change only adds its test with large letters.
- **Reference games.** Don't Starve Together puts what a click does beside the pointer and what a character says over their head, and lets them overlap; its letters are large and its lines short. Brogue CE, DCSS and Shattered Pixel Dungeon give messages a row of their own, which nothing else may use. We keep both ideas we had: a row for what the island says, and words over things, with the words over things giving way.
