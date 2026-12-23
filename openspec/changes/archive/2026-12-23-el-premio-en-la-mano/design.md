## Reference games

- **Shattered Pixel Dungeon** (`Badges.java`, `displayBadge`; `BadgeBanner`; `WndBadge.java`): a badge is a picture first, with a shine the moment it is won, then its name in the title's colour, then what it stands for. Borrowed: picture, name, what it is, in that order and those inks. Rejected: the banner in the middle of a run. Ours open at the run's end, which `lo-ganado` decided.
- **Brogue CE** (`RogueMain.c`, `gameOver` and `victory`): the feats of the run are listed right under how it ended, each with its description, and only those won. Borrowed: right under the player's own fate, and no empty heading. Rejected: feats with no use; every prize here is something the next run has or shows.
- **DCSS** (`end.cc`, `end_game`): the last screens list the inventory and the notes of the character that is gone. Rejected: nothing in them is for the next one.
- **Don't Starve Together** (wiki: Skins, Skill Tree; `docs/REFERENCE_DST.md` "What carries between worlds"): what an account wins is worn from its own screen between games. Borrowed: looks tell where they are put on.

## Decisions

- **My row, my prizes, the next run, then the others.** With four dead the prizes began at the frame's bottom edge. Whoever reads the screen reads their own first. The tip for a cause is said once, on the first row shown, so the reader's own row has it. `RunSummary` now keeps a tip on every entry and the screen leaves the repeats out.
- **One after another**, 0.35 s apart after half a second, each with the sound of picking a keepsake. Each keeps its place from the start, so nothing jumps. With "Reducir destellos" they are all there at once. They wait while the landing card plays over the summary.
- **A keepsake won comes along by itself** when a place is free. The prize says so ("Ya va en tu bulto") or says it waits ("Escógelo en Recuerdos"). It never takes the place of one the player chose. A player who wants an empty bag puts it back on the page.
- **Points are still the player's to spend.** Buying for them would hide the only choice of the page.
- **First islands are not said on a first run**, when every island is new. One line holds them all, and one the people. Only people who remember the player from run to run count (`te-conozco`). The secret cay is off the journey, so it is never among them.
- **The album closes before the keepsakes.** The knife reads the profile's killed kinds, which the album writes.
- **Sharks.** The tag is read only by the knife. The bull shark and the reef shark had it already.
- **Solo.** One offline player gets all of it. In co-op each peer reads its own profile, so nothing is sent.
