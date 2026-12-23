## Context

Each promise was true when it was written, or nearly. Then the red tide, the identify game, the limits a day, the pot and the companions' meals each came with their own path, and the words stayed.

## Reference games

`reference/` is not cloned on this machine, so nothing was read again for this change: no file of Shattered Pixel Dungeon, Brogue CE or DCSS, and no wiki page of Don't Starve Together. What it leans on was borrowed by earlier changes and is written in theirs: the line built from the effects and the "(+6 útil)" of Brogue's food check (`damage-feedback`), and the risk told for whoever holds the item (`por-encima-de-lo-dicho`).

## Decisions

1. **The manchineel is the POISON status, not a second kind of cure.** No spec says that nothing cures it; "Harm from items" says noni cures poison. A loss over time or a faster drain whose data says `cause = poison` lights the status for its seconds, with no drain of the status's own. So the row, its time on every peer, the spoken line, the saved run and the noni's "nothing to do" check all follow from what was there. The numbers stay, and so does the death: the status's own drains stop at 1 health, the manchineel's loss does not.
2. **A poison's faster thirst is kept apart from the others** (`_poison_boosts`), so a cure ends it and leaves any other. No item brings one of those today; the test makes its own.
3. **What a player had today travels with their meters** (`gains_taken`: the effect's number and the day). The claims live in the host's run record and never leave it, so a client's line could not know. The alternative, sending the claims, would send every limited thing of the run. The run record stays the one that decides; this is its echo, so on going on with a kept run both go back to the arrival's (`RunSave.worst`), where every other cost of the visit stays.
4. **A used-up gain is nothing to do.** With the line telling the truth, a second milordo at full thirst would show an empty promise and still be spent. The host refuses it, as any use that changes nothing. The refusal has words of its own ("Por hoy ya no da más."): the ones for a full meter would be a lie at 46 Ánimo. A gain for the players nearby is weighed on each of them (`EffectApplier.lands_on`), so a song is no waste while a friend beside needs it.
5. **Chances are read from the roll group.** `chance` outside a group is not rolled for a meter gain (the host ignores it), so it is not said either. The weights are not told ("A veces", never a percentage), as with the raw fish.
6. **The rum's row says "2 seguíos: visiones".** The window between swigs is a tuning number, and "seguíos" is true of any that a player would call that.
7. **The visions are called visions.** The word list said "alucinaciones" and the HUD's mark says "Visiones": one name a thing.
8. **Turned food keeps its card's rows** and changes what they say. Rotten food loses the rows of roasting and drying (it comes out rotten, or is not taken) and the recipes that ask for a kind of food, which never take a rotten one.
9. **One rule opens a can** (`ItemUser.opened_use`): the food none of whose uses on oneself goes without a tool. The pot and the companions ask it; nobody names the can. A coconut can be cracked on a rock, so it goes in the pot as before.
10. **Without the tool a can is no food to a companion**: the talk stays, and the row says what is missing. The other choice, a refusal, had only words about raw and rotten food. The fire's row (`Candela`) passes over a can nobody there can open, or it would send for one the pot turns down.
11. **A companion eats the can with no risk.** They have no poison to suffer; what turns raw fish down is that it is raw. `test_la_jama.gd` pinned the can as "can poison or hurt" and is re-pinned.
12. **The red tide gets one line per companion.** They refused a good roasted fish as "crudo, podrío o sin nombre". Ten lines are cheaper than a false one.
13. **The tip for the thirsty says to drink before leaving.** Filling jugs was good advice in a game where the bag could be drunk from at sea; the host refuses that (`AT_SEA`).
14. **The bait names its four takers whole.** "Al perro o al tiburón que te ronda" sent people to the feral dogs, the hammerhead and El Tigre, who don't take it.
15. **A row too long loses its gains first.** The rum's visions made its row longer than the notice's 392 px and pushed out the thirst it brings later; a full player's rotten food and noni already lost the health it takes and the poison it cures. In that short form the row says harm, loss, cure, gain.

## Risks

- **Balance, small and all from decisions of the review**: a noni now saves up to 45 health and a doubled thirst after a manchineel; companions have two more waters and one more food; a can put in the pot or fed costs a use of the knife or the pliers; a downed teammate given a suero is 10 cooler.
- Both `gains_taken` and the poison's time are sent 20 times a second with the rest. The list holds two whole numbers for each gain had that day, and forgets the ones of other days.
- A run saved before this change has no `gains_taken`: its line may promise again a gain had that same day, once, and the host still says no.
