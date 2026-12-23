# Design: por-que-se-mueve

## What there is today

A row shows a number, a bar and an arrow for how fast it moves (`trend marks`), and a change that comes at once floats beside it. How much and which way were covered; why was not. Checked on main 57bdc88a: 76 findings over everything that touches a meter, each read again against the code by somebody trying to refute it; 59 left standing.

## Decisions

- **D1. The word stands where the question is asked**, beside the bar that moves. A window of "why is my energy low" would be one more thing to find.
- **D2. Silence is the normal state.** A meter at its own pace says nothing. If every row always had a word, none would be read.
- **D3. The largest cause, one or two words.** Swimming in the sun with a sting reads "a nado". Whoever fixes that one reads the next.
- **D4. Read, not sent.** `MeterWhy` looks at what the rules look at (`PlayerBody.meter_context()`, the auras, the work in hand) on the peer that draws. A client knows the ground, the sky and its own statuses already. What only the host knows (how much a poison has left) is not promised.
- **D5. Advice keeps its colour.** A word that says why goes quiet after 5 s. One that says what to do stays lit, because it is still true.
- **D6. A lesson once.** What the word cannot carry (a rule with two halves) is a sentence, and the balsero says it, once a run. The two that name what is missing come once an island, because on the next one the player may have forgotten and the answer may be the other one.
- **D7. An arrow holds.** The body that mends drains Hambre at exactly the two-arrow threshold, and frames of uneven length flipped the arrow three times a second. An arrow now goes only under 0.9 of its threshold. No lower: the Maestro's own hunger sits just under the pace of work, and would keep the two arrows of a job that is over.
- **D8. Three rules are said and not changed**: mending needs both meters at 50; standing still in the sea costs what swimming does; nobody lies down between 15:00 and 20:00. They are balance, and the final difficulty check is about to run.
- **D9. The advice looks at the clock.** "Come o duerme" at four in the afternoon would send the player to a key that refuses them, so at those hours the word is "come".
- **D10. At sea the balsero has other lines**, and they hold aboard, on a board and in the water alike: which of the three it is changes faster than a line is read.
- **Solo.** Every word and lesson is about one's own body and needs nobody. With friends, "cayó alguien" and "compañía" join in.

## Reference games

- **Don't Starve Together** (wiki: *Sanity*, *Health*, *Hunger*): an arrow on the badge says which way and how fast, never why; players learn it from the wiki. Borrowed: the arrow, long ago. Added: the reason.
- **Brogue CE** (`handleHealthAlerts` in `Time.c`; the sidebar's one-word states) and **DCSS** (the status lights; every change a row of the log in `message.cc`): a state is one word beside the bars, and the first time something bites it is written down. Borrowed: the one word, and the line the first time.
- **Shattered Pixel Dungeon** (`Regeneration.java`, `Hunger.java`): regeneration depends on hunger and the game says "you are starving" and no more. Rejected: a rule the player has to guess.

From our earlier changes' notes and from memory; their sources were not read again for this one.

## Risks

- **Too many words.** Hence D2, D3 and D5: silence at the ordinary pace, one cause a row, and quiet after 5 s.
