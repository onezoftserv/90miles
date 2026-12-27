# Design

**Reference games.** The three roguelikes keep their saves in files of their own and leave copies to the player (from memory, the checkouts were not at hand). Our notes on Don't Starve Together say its progress hangs from an account of its maker. Borrowed: neither. We have no account and want none, and a phone already has one that its owner chose.

**D1. All of the folder.** Android copies the app's own folder, up to 25 MB, without its caches ([Auto Backup](https://developer.android.com/identity/data/autobackup)). Ours holds a few kilobytes of saves, five logs, and the engine's store of compiled shaders, about 7 MB on a computer after a day of tests. Leaving the shaders out would need a list inside the program that only the long Gradle build can put there. They do no harm: with a store spoiled on purpose the engine says "Failed to load cached shader, recompiling" and goes on.

**D2. A run may be on two phones.** The old phone keeps its copy. That gives nothing that copying a file does not give on a computer, and there is no ranking to cheat. The copy also takes the random number by which a host knows a friend again, so the two phones are one player to a third person's game: the second to come in gets the balsero of the first, who is put out. Whoever gives the old phone to somebody clears the game's data there (Android's Settings), and it is a new player.

**D3. What the store is told.** The help page of Google Play's form does not speak of the phone's own backup. Nothing of it reaches us, so the answers do not change; the player reads about it in "Tus datos".

**D4. It takes back a line of `tus-datos`.** That piece left the game out of the backup so that "when you delete the game, it is deleted too" had no exception. The exception is the player's own account, they turned it on, and what they lose without it is everything they have lived through. So the text names it and the copy lets the phone do it.
