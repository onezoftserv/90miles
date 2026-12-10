# Proposal: el-inspector

## Why

Ramón's reef is the first place a run meets a person, and the lobster in his traps is the best food of the early game. Nothing there asks the player to think about being seen on land. A fisheries inspector who turns up on some runs makes the same reef a different stop: the same lobster is now contraband, and Ramón, who jokes about the State's lobster on every run, has to say it quietly. It is the system in one small man, and it is daily life: the thing you fished yourself is not yours while somebody with a form is looking.

## What changes

- **Garrido**, a handwritten NPC (es + en, formal voice) who stands beside the lobster traps on island 3 on about half the runs (one roll from the run seed; `npc_inspector_garrido.tres`).
- **Contraband in sight.** While he stands there, a living, visible player within his sight (6 tiles by day, 3 from dusk to dawn) who carries lobster is stopped: he calls it on every peer. Six seconds later he inspects them: the lobster they carry, and any lying loose within 3 tiles of him or of them, is confiscated, and a fine with it (worth 3, taken the cheapest way: units of the least valuable other thing they carry that cover it; tools and what they wear only when they carry nothing else of value).
- **Running.** A stopped player who gets 9 tiles from him before the inspection has run: the patrol is brought sooner by the informer's own call and he signals every 20 s with a noise the patrol hears, until he is bribed or the day ends.
- **Hiding it.** He takes only what he sees carried or lying near. Lobster left on the ground out of his reach, in a trap, eaten, or carried past him hidden is safe. A player found clean owes nothing.
- **The bribe.** A player who has met him holds out an item of value (worth 4, not lobster) and pays with the hold. The party is left alone for the rest of that day.
- **Ramón, watched.** While the inspector stands there unbribed, Ramón says his `watched_` lines in the place of his own: the favour is offered, reminded, paid and thanked quietly. The favour itself does not change: the wood is taken, the lobster and the rope are paid, the recipe is taught.

## Solo

One offline player has every way through: not carry it, hide, bribe, pay the fine, or run. No rule needs a teammate. In co-op a stop is one player's; the bribe and the call to the patrol are the party's.

## Calls made without the owner

1. Half the runs. Often enough to be met, rare enough that Ramón's reef is not always a checkpoint.
2. Lobster only. The study names turtle too; there is no turtle item yet, and the list is data.
3. He does not search the chest or the raft and never chases. He is a man with a form.
4. A bundle (jaba-amarra) is not used: hiding is not carrying it.
5. Ramón still pays in lobster under his nose. He says so, and says to eat it or hide it; a 2 s meal inside the 6 s stop is a legal way out.
6. He names no real body and quotes nobody. "Inspección Pesquera" is two common words.
