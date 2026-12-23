## Context

`meter-voices` had every peer work out a teammate's line from the run's seed, so nothing is sent. `no-me-repito` (its D3) gave each step eight lines and left them out of the player's memory for that reason: one profile could not choose alone. The count after that says it was not enough: a run says a step four times, so two runs of eight lines share several.

## Decisions

- **D1. The host's profile stands for the party.** Endings already do this (`Finales.next_tellings`): the host puts in the run's state what everybody must read alike. Here it is one byte for each set of lines: the place where the set starts. From there each set takes its turns, as it did from the seed.
- **D2. One place a set, not one message a line.** Nothing is sent when somebody speaks. Each peer counts, in the run's state, how many times each player has spoken from each set, and a client that joins late takes the places and those counts with the rest of the state. Two screens can still count differently: a wound that starts and ends while one player has a screen open is not said there, and one that is on when a friend joins is said once more on the friend's. So the host's counts also go with its sky, every ten seconds, and the screens are level again before the next one.
- **D3. The memory is the one there is.** The lines go to `Perfil.heard_lines` with the rest of what was read, by id. It keeps 1000 now and not 600: alone a body says about nineteen a run, and a party of four up to four times that.
- **D4. A teammate's lines are kept too.** The first version kept only the player's own, and a reviewer found what that does: a set the host never speaks from never moved on, so a friend beside El Recomendado, who has slogans of his own, said the same four heat lines in every run with that host. Their bubble was read on this screen, so it counts as read.
- **D5. A run with no word from a host starts at its seed**, as before: a session a test makes by hand, or a state that does not hold the places.
- **D6. The first run reads each set from its first line**, which is the plainest one. Two players do not start on the same line, because their look slot moves the start on, as before.
- **D7. Every set counts its turns.** Only the meters' steps did, so the second burn of a run, or the second time a player reached for the aloe, was word for word the first.
- **D8. A run left for later keeps what was read.** Going on begins the island again, and what was gained there is not kept. Words are not a gain: whoever read them has read them. So the list goes with what the stay cost (`now`), and the places are worked out again from it.
- **D9. A run given up was read too.** Nothing of it counts, but the next one does not open with the same words. The same for a guest who leaves, for a run left for later (whatever is played next, alone or with friends), and for one cut short by a crash that a new one takes the place of. Before this change the seed hid it; with a memory, whoever gives up early would have read the same first line every time.
- **D10. Where a set starts looks at the four lines that follow**, about what a run says of one: it is the place where the last read of those four was read the longest ago. The first line never read is not enough: a guest reads from the second line on, and alone the next day would have read the first and then three of the night before.
- **D11. Two windows on one profile keep the order.** When both save, a line read again goes to the end in the file too. It stayed in its old place, and after one round of a set every run started at the same line.
- **D12. The hints keep two ways each** (the still, the seawater pot, the catcher). They teach a recipe and are said once an island at most, when they are useful.
- **D13. The joke never hides the advice.** Each new line still says what the old ones of its set say: a roof or the water and never a palm, aloe or let it dry, a noni or wait. Where there is no roof, only the water.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- Don't Starve Together (wiki "Quotes", "Hunger", "Sanity", noted in `meter-voices`): a character speaks in their own voice when a need becomes pressing. Borrowed there, and kept. Rejected: that one character always says it with the same few sentences.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several texts under one key, drawn by chance. Borrowed: the texts. Rejected: chance, which repeats by luck.
- Shattered Pixel Dungeon (`journal/Document.java` `isPageRead`, noted in `nadie-empieza-de-cero`): what was read is kept across runs. Borrowed for where each set goes on.
- Brogue CE (`RogueMain.c` `levelFeelings`, noted in `cada-cayo-su-nombre`): one message for a thing, always the same. Rejected here: these are said twenty times a run.

No code or text was taken from any of them.

## Risks

- In a party, a guest reads lines by the host's memory and may meet one they read last week with other friends. The alternative is that two screens show two texts over one head.
- The bots that play whole runs have no profile, so they read each set from its first line now and not from the seed's. Nothing they do depends on it.
