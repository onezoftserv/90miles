## Context

`te-conozco` made the RETURNING condition work for eight people and `nadie-empieza-de-cero` made tied entries of one state take turns. This change is the writing that uses both.

## Decisions

- **Two or three short lines, not the whole introduction.** A stranger's greeting tells who they are; to an old face that is what bores. What stays is the rule a player needs there: Yoyo's three parts and the sunset, Garrido's fine and the settlement in advance, Eusebio's little something, the swap at the pile, the water for a story, Rosita's two ropes, Fefa's bulb. `test_otra_vez_tu.gd` lists the words that must survive in every variant.
- **True whatever happened before.** A known face is all the profile knows. So nobody says where they met (most people stand on more than one island), what the player bought, how they left, or how it ended. "Which story did you tell me last time" became "make it a good one", and "that thing you took" became "here to return something?".
- **Three ways, tied.** Same priority and the same condition, so `NpcTalk` rotates them. With three, a player who meets someone every run hears each one every third run at most.
- **This run still comes first.** The mangrove, the dark lighthouse, the freighter and the hurricane keep their greeting, with a known-face version one priority above. The rest of the order is as it was.
- **Everyone laughs in their own way.** Three readers went through the lines together to catch two people telling one joke (seven did), a word no Cuban would say, or an English line that was only a translation. Tomás opens every sentence with a year; Garrido files things; Gary makes simple sentences; Caridad uses whole words and usted.
- **The three who are left out.** The drowned man says nothing, the smugglers do business without greetings and never want to know anybody, and the lieutenant is met once, at the end.

## Reference games

As read for `te-conozco` (its design has the files): Shattered Pixel Dungeon picks what the ghost and the shopkeeper say by who stands there and does not introduce a quest twice (borrowed: the introduction is for strangers); DCSS looks speech up from the most particular to the plain (borrowed: place and moment before acquaintance); Brogue CE keeps nothing but scores (rejected); in Don't Starve Together the Crabby Hermit's lines change as she comes to know the player (wiki "Crabby Hermit"; borrowed: several sets, no meter). No code or text was taken from any of them.

## Risks

- After four or five runs each person's three greetings have been heard. By then the chat lines and, in the next change, what people say about this run carry the talk.
