## Reference games

- **Shattered Pixel Dungeon** (`WndGame.java`, the "start" button of a dead hero; `HeroSelectScene`): a new game after a death goes through the hero select, on the hero just played. Borrowed: the choice is offered at the run's end, on the one just played. Rejected: passing through it every time; our restart is one press.
- **Shattered Pixel Dungeon** (`Badges.java`, `VICTORY_WARRIOR` … `VICTORY_ALL_CLASSES`): a win with each class counts apart, and all of them count together. Borrowed: that is the reason to try the next one. Rejected: a badge for it; the window where the oficio is picked is the place to read it.
- **DCSS** (`newgame.cc`, `_set_default_choice`, the "Tab" line): the last character is one key away, anything else is a menu. Borrowed: the same split, "Otra vez" for the same again.
- **Brogue CE**: one adventurer, nothing to choose. **Don't Starve Together** (wiki: Characters; `docs/REFERENCE_DST.md`): the character is picked on joining a world, not after a death. Nothing to borrow.

## Decisions

- **Only for a lone player.** A party goes from the summary to its lobby, which has both rows. Its summary says the keepsakes alone, because the oficio is still to be picked.
- **After picking an oficio, "Otra vez" has the focus**: the player chose it to go. Closing the window with nothing picked goes back to "Tu oficio".
- **The window opens on the oficio just won** when there is one, else on the saved one.
- **A landing counts for everybody aboard the party**, as the landings and the keepsakes already do, so a player who died before it has the oficio's flag too.
- **The flag is the one on the summary's strip**: it stands where the player has already been. No line about it before the first landing, when it would only say that nothing has landed.
- **Solo.** All of it is for one offline player; nothing is sent.
