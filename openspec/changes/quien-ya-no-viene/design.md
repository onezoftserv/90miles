## Reference games

- **Shattered Pixel Dungeon** and **Brogue CE** are played alone: a kept game has one player, and nothing to tell anybody. **DCSS** too. Nothing taken.
- **Don't Starve Together** (our notes in `docs/REFERENCE_DST.md`, "When a player disconnects"): the server keeps each player, and who is out of the world is the server's to say. Borrowed: the host's list is the only one, and the others get it whole.

## Decisions

- **The whole list, as it is put back.** `forget_removed` already tells everybody when somebody returns, one name at a time; the list itself never went out. Sending all of it means that hearing it twice does no harm.
- **To those in the lobby only.** Whoever comes in later gets it with the lobby, as before.
- **The same checks as on joining** (names cleaned, causes known), in one function.
- **Solo** never reaches this: a lone player's kept run is another file, with nobody in it to lose.
