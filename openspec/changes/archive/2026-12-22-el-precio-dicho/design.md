## Decisions

- **The word, not the number.** "te cuesta Salud" is how the promise already says it; the amounts stay in the data.
- **Wrap in the prompt, not shorter labels.** Eight labels were too long today and a player's name can be too; one rule covers them and the next one.
- **0.05 s a glyph past 30** on top of the old 2 s: 80 glyphs stay 4.5 s. Speech bubbles use 0.07 with a lower base; a notice sits where the player already looks.
- **A refusal yields to an alert after 2 s**, so the longer time never hides a raid.
- **A test reads every set piece**: an effect that takes an item or Salud must be named in its label, so the next piece cannot hide one.

## Reference games

- **Shattered Pixel Dungeon**: a choice names its price in its own words (`read_empowered` in `messages/items/items.properties` says the second option takes twice the charge). Borrowed: the cost before the press. `ui/GameLog.java` keeps the last three lines up instead of timing them: rejected, our row shows one line, so its time grows instead.
- **Brogue CE** (`confirm()` calls in `Items.c`) and **DCSS** (`yesno()` in `shopping.cc`) ask again before a costly act. Rejected: our hold already is that second thought, once its words say the price.
- **Don't Starve Together** names the act over the thing and lets the player find the cost out: rejected for what cannot be undone.
