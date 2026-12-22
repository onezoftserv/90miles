## Context

`docs/GAME_DESIGN.md` has always called the tone "Dark comedy with real stakes; Cubans laughing at the worst day of their lives". The heavy lines kept the stakes and forgot the laugh, partly because `docs/LORE.md` said nothing may joke near a death.

## Decisions

- **Choteo, not mockery.** A Cuban wake has coffee, gossip and the dead person's best stories. So a line about someone missing laughs through *their* quirks (Yunior's uncle was late to everything, Octavio never learned commas), through the speaker's own trouble (Ramón's sea answers like a government office) or at the system (the Cuban mail is twenty years late, which is on time). No line laughs because someone died, and no line is cruel to a teammate.
- **Keep the fact, move the last word.** Most rewrites keep the first sentence, which tells the player what happened, and change the last one, which is where the line used to fall silent.
- **The line a player hears every run counts most.** Ramón's two lines about the blue raft open every run that reaches a reef, so they were rewritten first. His son stays missing: the photo's quest and its endings do not change.
- **Marisol's husband.** "Se viró y él no salió" told a player, in the second line of a seven-month-pregnant woman, that she had watched him drown. She now says she has not seen him since and that he must be looking for parking. The baby is still "Esteban, como su papá", which works either way.
- **The rites.** Five of the six pools are drawn at random after a death. Each line now has one small laugh and still ends on going on.
- **What was left alone.** Threats, warnings, official satire (dry on purpose), and quiet lines that are warm: the señora's stories, Rosita's house, Caridad reading the stars.
- **The test asks for a look, not for a joke.** A machine cannot tell if a line is funny. `test_reirse_de_to.gd` finds the lines a person says that carry a word of death or weeping and wants each one listed with its laugh, so a new one cannot arrive unread.

## Reference games

- Don't Starve Together (wiki: "Characters", "Ghost Characters", "Wilson/DST quotes"): characters comment on their own misery with a dry joke, and death is a nuisance more than a tragedy. Borrowed: the speaker is the butt of the joke. Rejected: death with no weight; here the party remembers who is missing.
- Shattered Pixel Dungeon (`messages/actors/actors.properties`: the Sad Ghost, the wandmaker): a sad errand told in earnest, with the comedy kept for the shopkeepers. Rejected: that split is what we had.
- Brogue CE (`Globals.c` and `GlobalsBrogue.c`, the captive monsters' and flavor texts) and DCSS (`dat/database/godspeak.txt`, `monspeak.txt`): grim worlds with jokes in the margins (Xom's asides). Borrowed: the driest voice may carry the joke, as Caridad does.

No text was taken from any of them.

## Risks

- A joke wears out faster than a plain line. The next change (`nadie-empieza-de-cero`) makes people avoid the lines a player already heard in earlier runs.
