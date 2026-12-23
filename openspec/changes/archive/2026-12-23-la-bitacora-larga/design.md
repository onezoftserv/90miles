## Reference games

- **Shattered Pixel Dungeon** (`Rankings.java`, `Record`): each record keeps the date, the version, the hero's class, the depth and the seed, and the table holds a fixed few by score. Borrowed: date, version and class beside the result. Rejected: keeping the best by score; ours keeps the newest, because the question later is how the player changes.
- **Brogue CE** (`RogueMain.c`, `saveRunHistory`; `MainMenu.c`, `loadRunHistory`): every run of a player goes to a history file, with its seed, date, result, depth and turns, and the statistics screen is made from it. Borrowed: a history longer than what the page shows.
- **DCSS** (`hiscores.cc`, `scorefile_entry`; the `logfile`): one line a game with everything known of it, from which every later table is made. Borrowed: write the facts now, decide the tables later.
- **Don't Starve Together** (its list of past deaths; our notes do not cover it and the wiki could not be read from here): the last deaths with the character, the day and the cause, which our page already has. Nothing more taken.

## Decisions

- **Plain facts, no score.** v2 decides what counts; the entry holds what a score would be made of.
- **100 runs.** An entry is about 200 bytes, so a full log is about 20 KB in a file written a few times a run. It is two hundred hours of play for someone who takes two hours a run.
- **The time is UTC seconds**, so a computer that changes zone does not reorder anything. It stays in the player's own profile file; nothing is sent.
- **The version is the title's** (`NetVersion.version()`, with the build number in a built copy).
- **The level is the one the run was played at** (the host's, in co-op), not the one it left.
- **The party is everyone on the summary**, those who were taken out included.
- **A detail that cannot be read is left out**; the run's line stays.
- **Solo**: exactly one offline player logs a party of 1. In co-op each peer writes its own profile.
