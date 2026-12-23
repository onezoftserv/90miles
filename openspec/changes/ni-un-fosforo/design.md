# Design: Ni un fósforo

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/hands.md`, section 2, and the try of the rule in `v2-specs/medidas/tries/fosforo.md`.

- **Six things make a flame today:** the two fires (`fire`, `small_fire`; neither needs a lighter, it only shortens the work), the raft's stove, the raft's lamp, the flare, and a torch or a chismosa, which light themselves in the hand at night (`LightKeeper.carried_kind`). Closing the recipes would not close the last.
- **What a run loses without fire** is sleep where there is no roof (19 of 24 mangroves, 8 of 12 reefs at island 3), sight by night (2.5 tiles against 4.5), what holds the crabs, hot food, and the fishing boat by night. It does not lose water: every island has some that needs no fire.
- **Without it the careful bot landed the same nine numbers** as with it, and slept less. As a rule with nothing more it is a list of things that stopped working.
- **There is one neighbor in the game,** `others_fire` (`scripts/world/humareda.gd`): one stay in five, from island 2, once a run. It is an ordinary fire, on the far point, 420 s long, that brings the guard: after 45 s where no boat sails, at once where one does. Lit 30 to 90 s after a landing at dawn it dies at 450 to 510 s, as the first night begins (420 s). Where the roll left no patrol (seven mangroves, reefs and rocky keys of ten) the smoke makes one, and it stays: from then on every launch by day is seen.
- **No soldier puts a fire out.** A squad goes to every fire that burns on the island, one's own too, and while it is out nobody lies down. What ends a fire is its clock, the rain, or the hold of any player who presses "Apagar".
- **Any water is `SWIM` in the code** (`scripts/player/movement_model.gd:46`), shallows too, and the body still says so on the first dry tile. On 8 of 23 first islands every way home crosses two to four tiles of shallows.

## Goals / Non-Goals

**Goals:** fire as something fetched, with a walk in the dark and a clock in the hand; the guard as the reason not to stay by it; the same kitchen as ever once it is home.

**Non-Goals:** cold as a meter; a new kind of fire; a neighbor in person; anything taken from who has fire already.

## Decisions

- **D1. Fire comes from fire.** One sentence that answers every case: a lighter, a flint, a friend's torch, the stove, a flare, the scrub that the midday sun set smoking. `Llama.near(session, at, whose)` is the one question, asked by the crafting of the two fires, by the raft's stove and lamp and by a light in a hand.
- **D2. A neighbor on nearly every island.** `others_fire` with chance 0.999999 (`las-medidas` D14) and `min_island` 1, and 720 s of fire, as values held over two files (`las-medidas`, "Values over held files"): with 420 it would be dead just when a party that built the raft first needs it. The run's mark (`set_piece:others_fire:lit`) is set as ever, and `Humareda.light_now` and `IslandTravel.print_words` (of `mas-letra-chiquita`) pass over it while `Medidas.on(&"fosforo")`: with no mark at all, or with the mark of island 1, every heading that sells a visit would lie. The keeper and its smoke stay as they are; its point is the farthest one a player can walk to from the raft, where there is one, and a boat that came only for it goes home (D11). It is still the same piece, which is why it fits: what was a curiosity is the job of the evening. **The rain is what ends it,** more than its clock: of 70 fires on islands 3 to 5 the rain put out 37, half of them within two minutes. So one that the rain put out is lit again, once, by the same hand nobody ever sees, 30 to 90 s after it stops.
- **D3. The stick.** Without it one needs a bottle and a rag, or a rag and dry grass, before there is any errand at all, and the first island may not give them in time. Driftwood is on every beach, it is what a fire is made of, and it is what a neighbor would hold out. Ten seconds is 40 tiles of walking and 60 of running, and an island is 60 to 120 across: one goes with two or three of them, and more if the way is through roots or round a patrol. The wood that burns on the way is wood the fire will not have.
- **D4. It burns by day.** A flame that is only fetched at night is fetched in the hour the guard, the crabs and the dark share. By day the point is reached with the sun out and the smoke seen: two ways to do it, and the player chooses.
- **D5. Three seconds of grace.** Taking the knife, handing the torch over, setting down a load: what happens with the hands on the way does not ruin the errand. Deep water does, and so does taking hold of a heavy find with both. Shallows do not: `TerrainQuery.stands_in` is asked and not the body's `SWIM`, or on a third of the first beaches no stick would ever get home. With El encargo, one alone sets a lamp down along the way or makes two trips; with two, one drags and the other lights the way.
- **D6. Beside a fire it spends nothing,** so that waiting for the rest, or for the guard to look the other way, costs no wood.
- **D7. A torch carries it across, and the raft's lamp ends the errand.** What burns in a hand goes on burning aboard: a torch has 120 s and a crossing of the middle lasts 90, so it lands lit if nobody dawdles. The lamp needs a flame beside it to be hung and burns from then on as it does today: whoever hung it is a neighbor themselves. The first version had a squall put it out, at sea and on the beach. Tried, it was not worth its code (it went through the launch, the crossing, the result, a tow and the kept run): in 43 trips no bottle nor dry lamp lay on islands 1 and 2, and no pot before island 5, so the lamp comes when half of the errands are behind, and it is a prize.
- **D8. Laid beside a flame it catches at once.** The 30 seconds of rubbing, or 10, or 1, are what the lighter and the flint are for, and here they are for nothing.
- **D9. Where nobody lights one** (the lighthouse, the storm key, the shipwreck, the last bar) the flame is what one brought, and none of the four needs it: the lighthouse has a roof, a well and Caridad's lamp, the key has roofs, on the wreck a flare works, and nobody sleeps on the last bar.
- **D10. A dead tool with a joke.** Whoever carries a lighter will try it. It is refused before anything is spent, with one line of its own the first time, so nobody thinks it broke.
- **D11. The guard comes for the smoke, and goes.** With a fire on every point the patrol comes more often and earlier, and it goes to that point first. That is the trade: the launch opens while it looks there (`humareda_busy`), as on the island that has one today. But the boat that today's smoke makes stays for good, and with one on every island this medida would carry Operativo nacional inside it with no hour of the fuel and no word to the player: the bot's trips with it were nine minutes longer, all of them waiting for the dark. So where the island had no patrol of its own, it leaves once its squad is aboard.
- **D12. Clash with Temporada ciclónica only.** A squall every seven minutes puts out the neighbor's fire, the second one too, and burns a stick up in three seconds: that is not harder, it is the medida taken away.
- **D13. In code.** A light's state in a hand (`LightKeeper.lit_in_hand: peer -> item id`) is the host's and goes out with the marks it already sends. **On the ground** a light has no state today: every peer draws one over every lamp or torch that lies there in the lit phases, so an unlit lamp dropped at dusk would light itself and break the medida with one key. `WorldItem.lit` is host state, synced and kept; with the rule on `LightKeeper.refresh` draws and `_step_ground` burns what is `lit`, at any hour. **Driftwood is no row of `light_tuning.tres`:** it has no uses (`durability` 0, for which `Inventory.spend_use` returns at once), so it would burn for ever, and the step and hand sounds would take it for a lamp in every run. It is a `LightKind` in `candela_ajena.tres`, given by `LightKeeper` only with the rule on: 10 s a piece, 3 tiles, holds crabs at 2.5, seen from 14. The keeper holds the seconds left of the piece that burns and takes one unit of the stack in hand as it ends. **As one lands every body is off the island for a moment** (`left_island`), and that would put out what is in the hand: the grace holds through it. A run gone on with begins its island again and the neighbor lights again; what burned in a hand is not kept.
- **D14. Who can put it out.** Any player can put out any fire with a two-second hold, and the hint about the stick is right under that prompt. One new friend with the wrong key would leave four people in the dark until the next island. So the neighbor's is not put out by hand, and one's own says «Apagarla (otra no hay)».
- **D15. A cup of water for each.** A careful player can do without fire: they lose sleep and hot food, and land the same. The errand needs something one wants on any day, and that is water. One cup is four minutes of thirst, less than the walk costs on a big island, and it is there once. It is also what a neighbor does.
- **D16. A relay.** A stick in a friend's hand is a flame too, so two who walk side by side with wood in hand would both burn at once, and four would carry the fire no farther than one. The second catches as the first is on its last piece: in this errand company is worth something.
- **D17. The bot** fetches: with three to six pieces and no flame at home it goes to the smoke, by day if there is day left, comes back by the way it knows, and lays its fire. It hangs a lamp if it has one. `--medidas=fosforo`.

### Numbers

For the Duet chat (the merge does not wait): 2 tiles of reach, 10 s a stick, 3 s of grace, a neighbor on every island its families fit for 720 s, lit again once after rain, a cup of water a head.

Tried in a copy of the game with the run bot, alone, run numbers 1 to 20, each against itself without the medida (`v2-specs/medidas/tries/fosforo.md`). Twenty trips show a direction and not a rate.

| | careful, today | careful, with it | middling, today | middling, with it |
| --- | --- | --- | --- | --- |
| Landed, of 20 | 16 | 13 | 7 | 7 |
| Minutes of those that landed | 38 | 40 | 40 | 43 |
| Arrests (on island 1) | 2 (0) | 10 (5) | 7 (0) | 10 (5) |
| The raft up, median | 520 s | 702 s | 520 s | 702 s |

The careful one loses a little and the middling one nothing: grade 2, and it goes on Saturdays. What costs is the guard on the first beach and not the dark. If five arrests in twenty there are too many, `min_island` 2 gives them back and the first night is dark. The walk from the neighbor's to the raft was 82 tiles in the middle on islands 1 and 2 and 49 after them. The bot went only with wood to spare: 20 errands, 19 sticks caught, 13 got home, 11 made a fire; 71 times it had no wood, for the raft takes six of the nine pieces of the first island and an errand five or six. That is the other choice of the medida: the raft or the flame. The bot does not care for sleep or sight, so it says what the errand costs and not what a flame is worth. Two of the four mends that came of it (the second lighting after rain, and the words for when the guard is there first) were not tried.

## References

- **Shattered Pixel Dungeon** (`Torch`, `Light` as a buff with a duration; `Challenges.DARKNESS`): light bought by the piece, against a floor that is darker. Borrowed: a light in hand as a number of seconds. Rejected: lighting it anywhere, which is the thing taken away.
- **Brogue CE** (`exposeTileToFire`, "Update fire" in `updateEnvironment`, `Time.c`): fire goes from a burning cell to its four neighbors and stops at water. Borrowed: that nothing burns but from what burns. Rejected: that it spreads by itself.
- **DCSS** (Ignis in `religion.cc`: a god with one amount of flame that is given at the start and only goes down): fire as something one has a bounded store of. Rejected: the store; here one goes back for more, and somebody may be waiting there.
- **Don't Starve Together** (wiki [Torch](https://dontstarve.wiki.gg/wiki/Torch/DST), [Campfire](https://dontstarve.wiki.gg/wiki/Campfire/DST)): a torch that burns while it is held, faster in the rain, and sets fire to what it touches; the next one is taken in hand as one ends. Borrowed: all three. Rejected: the forest burning down.

## Risks / Trade-offs

- **An errand of forty steps each way on the first island,** where a newcomer has enough to do. The window's grade says so («Aprieta»), and the first night can be spent under the beached boat without it.
- **The keepsake and the oficio that are for fire** (the flint of "La chispa") are worth nothing here. The window's words say that nothing lights; no other medida makes up for it either.
- **A squall may put out the only fire twice.** Then it is a night in the dark, and the row says so («se apagó antes de que la vieran»). The next island has another. The guard does not: three soldiers stand by the only flame for three minutes and more, and then it is free again.
