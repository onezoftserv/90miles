# Design: el-viejo

## Decisions (each with its reason)

- **D1 Driven off, not killed (but killable).** Six landed hits send it off the nest for 120 s, which is what the party needs (the boat). Its 240 health lets a determined party kill it slowly, as El Tigre can be. A hit while it lies sunk only makes it rise at the striker: the six hits are taken while its head is up, in reach of its jaws, which is the risk.
- **D2 It watches, it does not hunt, at the nest.** It rises at anyone within 2 tiles, creeping or not: a guarded nest is not a stealth puzzle. The tell (1.2 s) is the counterplay: step back and it bites the air.
- **D3 No grab in the boss.** BESTIARY gives the plain crocodile a grab and drag; the boss keeps its 80 damage and bleeding and drops the grab, because a drag on a one-player party would be a death sentence with no teammate to hit it free, and the dusk and crab tricks already give the fight its shape. The plain crocodile's grab stays in TASKS.md.
- **D4 The dusk hunt is a window, not a chase.** Once each dusk it swims 8 tiles away for 90 s and harms nobody, then swims back. BESTIARY's "clearing the nest makes it return early" is dropped: the skiff work belongs to the islands thread and a shorter window would only punish working fast.
- **D5 Five crabs, one night.** The ITEM_FED counter answers CALM; the brain counts five and calls `Creature.sleep_for(360)`, a full night (dusk start to day start). Each crab is used up as it is handed over, so four crabs are a loss. Raw crabs are refused.
- **D6 Spawn data the spawner already had.** `chain_ids` and `poi_ids` existed on `CreatureSpawnRuleData` but the spawner never read them; now it does, so the boss is placed by data and nothing about the mangrove is in code.
- **D7 Rough art first.** Eight frames drawn by script in master palette colours, side-on like El Tigre: sunk with eyes out, rising, the lunge, swimming, asleep.

## Reference games

- **Brogue CE** (`reference/BrogueCE`): the bog monster and eel in `src/brogue/Globals.c` (`MONST_SUBMERGES`, `MONST_RESTRICTED_TO_LIQUID`, `MA_SEIZES`): hidden under the surface, it shows itself only to strike. Borrowed: sunk until it strikes (D2). Rejected: the seize; see D3.
- **Shattered Pixel Dungeon** (`reference/shattered-pixel-dungeon`): boss levels as set pieces with a trick (`levels/PrisonBossLevel.java`, `levels/CavesBossLevel.java`). Borrowed: the boss guards a place and the trick (dusk, crabs) beats it without a fight.
- **Dungeon Crawl Stone Soup** (`reference/crawl`): no submerging monsters remain (the old "submerged" enchantment is only a name in `mon-ench.cc`). Nothing to borrow.
- **Don't Starve Together**: the wiki's boss pages (bosses that leave rather than die; Bearger and Dragonfly guard ground) and "Pig King" / tribute pages: a creature that takes food and changes behaviour. Borrowed: the tribute that buys a night's peace (D5) and the boss that is driven off rather than killed (D1).

## Risks

- **Not playable until the mangrove merges.** Its spawn names the mangrove's chain and POI; the validator holds this PR until they exist.
- **80 damage.** A fresh player at 100 health survives one lunge with bleeding. That is the design's number; the tell is long enough to dodge.
