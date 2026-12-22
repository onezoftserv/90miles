## Why

With the game remembering what a profile heard and most lists long enough, `tools/text/voices.py` counts what still comes back from the run just before: 12 lines in a hundred, down from 47. A third of them are of three kinds. The news that nearly every run has (a squall, fog, the midday heat, a night in the guard's hands, each kind of island) had one line a person, so ten companions said the same ten things about the first rain. The player's own character has three lines for a meter at half and three for a meter at a quarter, and a run passes each of them. And a trader answers a poor offer with one sentence, the one word a player hears most when they are learning what things are worth. On the way we found that the companions praise a freighter on the shipwreck reef's other face, the yacht graveyard, where there is none.

## What Changes

- The ten companions have a second way to speak of the squall, the fog, the heat, the coast guard's form, the last cay, the mangrove, the dark lighthouse, the rocky key and the freighter. The people who live on the islands have one for the first four.
- Among the six yachts each companion speaks of the yachts, and the freighter's lines stay with the freighter.
- The player's character has eight lines, not three, for each meter at half and at a quarter: thirst, hunger, heat, tiredness, Ánimo and Salud.
- The five traders have two to four ways to say yes, thank for a gift, ask for more, turn something down and say there is nothing left. The companions with a flask have a second line for a full one, and eight people a second way to ask again whether they come along.
- 262 lines in Spanish and English, in the tone of `reirse-de-to`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "The common news in two ways" added.
- `ui-shell`: "Spoken meter lines" asks for eight lines per meter and step.

## Impact

`game/resources/dialogue/*_talk.tres` (25 files) and `meter_voices.tres`. No script changes. No price, meter, weather or rule changes.
