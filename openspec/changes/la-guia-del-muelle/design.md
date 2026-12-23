# Design

## The references

(From memory: `reference/` is not cloned here, so no line of theirs was opened for this.)

- **DCSS** ships a quick start and a long manual as two plain text files in its `docs` folder. Borrowed: the quick start is its own short file, and the long story is told elsewhere.
- **Brogue CE** keeps its help inside the game, one key away (`printHelpScreen`). We have that already: "Controles" and "Cómo se juega".
- **Shattered Pixel Dungeon** gives its guide away in pages found during play (`Document.ADVENTURERS_GUIDE`). We do that too (the libreta), and it is why this guide can stay short.
- **Don't Starve Together** explains almost nothing and sends people to its community wiki. Rejected for the parts that stop somebody from playing at all: a friend who cannot get in never reaches the wiki.

## Decisions

- **D1. Two files, not one.** LEAME.txt is read by somebody who has not opened the game yet; the guide by somebody who wants to play well. Each says where the other is and repeats none of it.
- **D2. Plain text in the zip, Markdown in the repository.** Notepad opens the first on any Windows; the second can be read on the project's own page. `build.guide` makes one from the other: capitals for headings, no marks, lines of at most 92 letters.
- **D3. Nothing that is a surprise.** Who waits on the second cay, what the wreck holds and the ways off besides the raft are not told, only that they exist.
- **D4. No number that is being tuned.** Costs, damage and prices change with every balance pass. It gives the few that do not: six cays, ninety miles, a day of twelve minutes, port 7777, 90 seconds to get up or come back, two keepsakes.
- **D5. The router by hand is told once, slowly.** The window in the game has two lines for it. The guide says what the router's page calls it, what goes in each box and to take it away afterwards. The order of "nobody gets in" goes from what is most often wrong and quickest to look at, to what cannot be fixed.
- **D6. With one player** nothing here needs a friend: the friends' part is a section of its own, and "what is kept" speaks of the solo run first.
- **D7. Read by strangers before it went in.** Six readers who had not written it: a beginner in each language, a bilingual editor, two who checked every sentence against the code, and somebody who opens routers for a living. They changed about half of it. The first draft sent the player to paddle toward the patrol boat, told a guest to press a button that only the host has, and called a public address "your home's address".
- **D8. The last joke is about the sun.** The first draft ended with a shark and the Straits. People who play this lost somebody there.
