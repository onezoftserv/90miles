# Even on a raft

## Why
Every review of whole runs so far read what a run had shown. This one took the other end (2026-12-27): the 2,700 texts that none of the last 48 bot runs had shown, read against the rules that decide when they come. 104 held up as wrong where they would be read. These are the ones about people, where a rule had to change and not only a sentence.

- Tomás, asked to stay on the last cay, can be talked round. It costs everybody 20 morale and he says "I'm coming". That cay offers only rafts (La Esperanza II comes there only for whoever brings Ramón's four traps along), and he will not ride a raft. The party paid, and he was left on the beach.
- Dayana's badge said "Can't walk" while she walked beside the player, and by saying it hid the thing that helps: aloe and a rag.
- Ramón, on the last cay, closed his talks with a boat that waits by the traps, three cays back.
- Under inspector Garrido's eye he told the party to eat the lobster at once, on a cay with a red tide.
- Caridad introduced herself to a *Maestro* she had known for five runs.
- The lady of the cay sold her stories to strangers only.
- Doctor Alfredo, handed a pill, said a moment later that there was not one left.
- Marisol, left behind by swimmers, spoke of a thing she would not climb on.

## What changes
- **Insisting buys the trip.** On the last island, a companion who was talked round rides whatever the party leaves on, within its seats. Tomás says so: "Voy, y hasta en balsa".
- **A badge asks for what helps.** A cure comes before "can't swim", which is what the old "can't walk" meant.
- **A talk closes with this island's favours.** What closes a favour laid on another island is not said here.
- **The words said under the inspector's eye go by the day**, as Ramón's own do.
- **Caridad says who she is once**; **the señora's stories are for everybody**; **a pill handed over takes back the "not one left"**; **Marisol answers a swim as a swim**.
- **Words in both languages**, about 45 lines of the people of a run: a count that did not add up, a boat named wrong, a friend's work claimed as the reader's, a time of day that was not this one.

## Impact
- Specs: `npcs-dialogue`, `escape-routes`.
- Code: `CompanionKeeper.may_ride` and `_talked_round`, `CompanionNeed`, `NpcTalk._closing`, `InspectorKeeper.reword`; words in `resources/dialogue`.
- No number changes. The one thing a run can do now that it could not: bring Tomás from the last cay on a raft, after paying the 20 morale it always cost.
