## Context

`OtrosOjos` (`con-otros-ojos`) already picks, on each peer, the way its own player has not said, from what the profile keeps (`Perfil.heard_lines`). A shout comes from the host as who, what and which line, and every peer looked the words up in the talk file: always the first entry of that state.

## Decisions

- **D1. A way is an entry.** A shout's other wordings are further entries of the same state under the same conditions, as with greetings. The plain one stays first, so somebody new gets the clearest sentence.
- **D2. Each peer picks for its own screen.** Two players beside the same camp may read two different shouts, which is what the coast guard and the landing lines already do. The host still says who shouts and what, so the message does not change.
- **D3. A shout in several lines is one way.** The informer warns twice and the committee too; the second warning answers the first. The way is picked at the first line and kept. A quarrel is a way of seven lines, and when it ends the next one starts, in the same stay.
- **D4. Lines that take turns pick by line.** A state marked `CYCLE` (hunger, refusals, the pitcher's stones) holds separate sentences, so the one not read comes first among them. It replaces the count the host kept, which began at zero in each run.
- **D5. What stays with one wording.** The notices that tell what a deal is worth ("the next crossing starts under tow") are read once a run at most and have to be plain.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`; `shout.cc` `monster_shout`, noted in `por-que-vinieron`): several texts under one shout, drawn by chance. Borrowed: several texts. Rejected: chance, which can give the same one two runs in a row while others wait.
- Don't Starve Together (wiki "Quotes" pages, noted in `se-corrio-la-bola`): each character has their own words for the same thing. Borrowed: that each shouter keeps a voice in every way they say it.
- Shattered Pixel Dungeon and Brogue CE: earlier changes noted nothing about shouts in them, so nothing is borrowed.

No code or text was taken from any of them.

## Risks

- A joke may hide the warning. Each way was read against what the shouter does next, and says it.
