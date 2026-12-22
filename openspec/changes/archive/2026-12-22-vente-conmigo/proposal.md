## Why

Talking to a rescued balsero is recruiting them. Eight of the nine companions join as their first line ends, with no word from the player (`docs/reviews/2026-12-22-companions-quests-endings-review.md`, finding 1). What they ask is real: water, food, a pill a day, no raft, no fire at night, two seats. So is leaving one behind: it is a loss on the summary, it rules out *Todos* and it can weigh on everyone's Ánimo. The game's largest commitment is made by the button that also reads a sign.

## What Changes

- The deal a companion offers ends with a question: "Vente conmigo" or "Todavía no". They join on the first.
- Told not yet, or walked away from, they stay where they stand, and each later talk asks again in one line. Going on without them is no loss: they never joined.
- The deals are worded as offers.
- Yunior still joins by a meal, and Ramón by his photo.

## Impact

- Specs: `npcs-dialogue`.
- Code: `companion_keeper.gd`, `npc_choices.gd`; data: eight `*_talk.tres`. No meter, chance or weight changes.
