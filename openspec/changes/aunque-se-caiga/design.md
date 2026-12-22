## Reference games

- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "When a player disconnects"): what a player earns toward their own account does not hang on how the server ends. Borrowed: the player keeps what is theirs when the host goes.
- **DCSS** (`end.cc`, `end_game`; `hiscores.cc`, `KILLED_BY_QUITTING`, `KILLED_BY_LEAVING`): a run that stops for a reason other than death still gets its line in the list, with the reason in words. Borrowed: the log says "se cayó la conexión". Its save is deleted there; ours is the host's and stays.
- **Brogue CE** (`RogueMain.c`, `gameOver`, `saveRunHistory` with "Quit"): the run history takes a run that was quit, marked so. Borrowed: the mark (`cut`), which is also how the count finds its place again.
- **Shattered Pixel Dungeon** (`Rankings.java`, `submit`): one run, one record. Borrowed: a run that goes on after it was counted keeps one entry.

## Decisions

- **It counts at once.** The bodies, the crossings and the libreta are only there when the host is lost, so everything adds up then as in any other ending, and is written. Holding it until they turned out not to be going back was built first and dropped: whatever came in between (another body in the same run, another run with the same host, a purchase in the lobby, the window closed) needed a rule of its own.
- **Not closed for good** (agreed with the thread that keeps co-op runs): the host's file is written as the run goes, so the same run can be opened again. The later end takes the place of the first count instead of being refused: the log entry marked `cut` with the run's seed is taken out and its number of runs given back.
- **The entry says what it paid** (`Perfil.LOG_PAID`): its islands, the XP it left carried, what it added to each count, and the best mile before the run. The end weighs the whole run again and pays what is over. It is in the profile's log and not with the guest's part of the run, because that part has one place, which another run may take, and because a host in another window of the same computer shares the log and not the part.
- **Whose body it is, the host says** (`CoopSession.OWN_BODY_KEY`). Within the 90 s, or in a run opened again, a guest gets the body that was counted: its XP is weighed whole, without what it was paid. After the 90 s they get a new one, which set out with what the first had learned: that is carried XP like any other and nothing is taken from it. Rejected: telling the two apart by the XP they start with, which is the same number for a background's own skill.
- **Nothing goes untold.** Gone straight back in, they never saw a summary, so the one at the run's end takes in what the first had: its prizes, its points and its skills. One who read it is told only what is new since.
- **No level.** The Experiencia level moves with how a run ended, and nobody knows how this one ends.
- **From the second island, or dead.** A run lost on the first beach is nothing to look at, and a summary there would be one more window before trying again.
- **A living guest who picks "Abandonar" or closes the window gets no summary and no count**, as before: their player waits 90 s and the choice is theirs. A dead one has nothing left to do there, and closing the window counts as leaving, as it does for the host's save.
- **`host_lost` is told before the players go**, so the shell still has bodies to read. Its other listeners put a screen up and read none.
- **Left as it is**: a guest who plays somebody else's run in between loses their part of this one (libreta, notes, counts), which has one place. What they count after coming back is paid only where it is over what was paid before, so a count can fall short there and never doubles.
- **Solo**: there is no host to lose. A lone player's "Abandonar" is as it was, with a test for it.
