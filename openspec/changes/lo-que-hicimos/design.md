## Context

The state `noticias` holds a line for each topic with the condition that brings it up, and `NewsKeeper` lets a companion say one every hundred seconds at most. The run's record already has a flag for each deed: the feats, the choices of the set pieces, the favors done, and the ones the keepers set. Nothing had to be marked anew.

## Decisions

- **D1. A deed is one more topic.** Its line sits in `noticias` like the rain's, after the capture and the hurricane and before the kind of island. The weather comes first because it goes; a deed holds for the rest of the run.
- **D2. One line, whichever way it ended.** A boss driven off and a boss killed, a raft taken apart and a raft through the window: the line is about the thing, true in every ending, under one `ANY_OF`. A line for each ending would be four hundred lines to say the same.
- **D3. Nobody claims they were there.** A companion can join after the deed. The words are those of somebody who heard about it, which is also funnier: each one compares it with something of their own.
- **D4. One voice a thing on each island.** Five companions would tell the wedding five times in ten minutes. The first to speak has it; the others have theirs on the next island, or as soon as the player talks to them. It holds for every topic, the rain and the planilla too.
- **D5. A robbed neighbour is worth a scolding.** The others' camp robbed is the one deed the companions do not like. They say so, each with their own laugh, and nothing else follows: no meter moves. The camp's own refusals already have a price.
- **D6. What is left out.** The drowned man and the party's own graves have their words and need no joke. The favors the companions themselves ask for are thanked by them. The barracudas, the moray and the dogs are fights of every run.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- Don't Starve Together (wiki "Quotes" pages, noted in `se-corrio-la-bola`): each character has their own words for the same thing. Borrowed: one voice for each deed. Rejected: a quote for every object looked at; ours are for what the party did.
- DCSS (`mon-speak.cc` `maybe_mons_speaks`, noted in `el-galleguito`): speech is data keyed by speaker and situation. Borrowed: the data. Rejected: the chance each turn; ours are said once.
- Shattered Pixel Dungeon (`Ghost.java`, noted in `te-conozco`): a quest giver's words change once the quest is done. Borrowed: that a thing done changes what is said. Changed here: the ones who speak are the friends who travel along, not only whoever asked.
- Brogue CE: its allies say nothing after they join. Rejected.

No code or text was taken from any of them.

## Risks

- A run full of deeds has more to say than time to say it: at one line in a hundred seconds, some are never called out. They come up when the player talks to the companion.
- A deed of the first island may be told on the third by somebody who had other news before. The words hold for the whole run.
