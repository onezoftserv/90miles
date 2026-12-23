## Decisions

- **The id beside the word, not instead of it.** `died_of` joins the details an entry may hold (`Perfil.LOG_TEXTS`), and `end` stays. The word is what is left to show for a run written before this, and for an id this game does not know: a cause that is no longer in the game must not turn into "unknown cause". A build from before reads the same file and shows the word.
- **No guess for old entries.** An old word could be looked up among both languages' names to find its id. No version is out yet, so the only old entries are the testers' own; not worth the code.
- **Not called "cause".** `la-cruz` keeps that word out of the profile, and its test reads the file for it.
- **It serves v2 too.** `docs/v2/` counts what ends runs; a word in two languages cannot be counted, an id can.
- **Reference games.** No mechanic is touched. Shattered Pixel Dungeon keeps the class of what killed the hero in each ranking and finds its name when the page draws (`Rankings.Record`: `cause`, `desc()`): borrowed, the id is kept and the name is made when shown. DCSS writes the killer's finished name in its score file (`hiscores.cc`, `scorefile_entry`, field `killer`): enough for a game in one language, rejected here.

## Solo

The log is each install's own and nothing of it is synced. With exactly 1 player, offline, it is the same page.
