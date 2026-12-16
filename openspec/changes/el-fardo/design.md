## Context

Set piece 10 of `docs/ISLANDS.md` is the only one rolled at sea: "Any crossing, 5%. A floating bale of something wrapped in plastic. Take it: smugglers come looking (rob or trade). Leave it: nothing." The crossing already floats things down lanes that riders take with a hold from the deck (flotsam), and some of them are no ordinary item: the bottle (`botella-al-mar`, its own pacing, weight 0 in the table) and the encounters (`crossing-encounters`). The smugglers (`los-lancheros`) stand on a far beach by night on 30% of runs; their file (`SmugglersData`) and their role (`SmugglersKeeper`) hold the sight, the 50/50 deal-or-robbery roll, the deal (two talks, everything carried for a 60% tow of the next crossing) and the robbery (4 s, everything but keepsakes, unless 8 tiles away). `SetPieceData` already has a `context` field (ISLAND or CROSSING) that nothing reads yet, and `SetPieceSites.rolled` gives every set piece its own dice (never at run seed 0, held off under GUT unless a test pins it).

## Goals / Non-Goals

**Goals:** the bale at sea on its own dice, a deliberate take, a warning that someone will come, its owners coming to the party's islands by night until they meet it, and the rob-or-trade answer by the smugglers' built rules; solo first; every peer; nothing else of the crossing or the run's own smugglers changes.

**Non-Goals:** opening the bale or naming what is inside; a boat chase at sea (`los-lancheros` rejected it for the same reasons: the cutter and the crossing beats own the sea); the run's own smugglers' roll, beach or deal; teaching the run bot to take it or to meet the smugglers.

## Decisions

### D1. A set piece of a crossing, on its own dice, once a run
`set_pieces/the_bale.tres` (`context` CROSSING, chance 0.05, `min_island` 1). Whether a crossing meets it is `SetPieceSites.rolled(piece, run seed, island left)`: its own dice keyed by the run seed, the island the crossing leaves and the piece's id, so a re-launch from the same island rolls the same, nothing else's dice move, run seed 0 never meets it and GUT holds it off unless a test pins it. Never on the final crossing: no island comes after it for anyone to come looking on. Never on a swim (`riders_swim` or no vessel integrity): there is no deck to haul it onto, and the extras already skip swims. Once a run: the host sets `set_piece:the_bale:adrift` when a crossing's finished plan still carries the bale, and no later crossing rolls it. "Leave it: nothing" stays a real choice made once; a second bale a few crossings later would make leaving it cheap.

### D2. The bale is a flotsam piece of its own
The bale (`fardo`) is appended to the crossing tuning's flotsam table with weight 0, as the bottle is: the weighted draw (`CrossingPlan._rolled_piece`) never deals it, and every other piece keeps its index, which the wire names pieces by. The draw's fallback (reached only by rounding) returned the table's last index, which would now be the bale; it now returns the last row with a weight above 0. It floats with its item icon cut at its waterline (`CrossingHazards.piece_look`, as every item piece), and its grab prompt names it by its item's name.

### D3. The beat is added by the host before the cutter, the Strait and the tiger
`CrossingFardo.applied` runs in the host's chain right after the bottle's (`CrossingBottle.allowed`) and adds one FLOTSAM beat in an open gap of the plan (`CrossingPlan.add_adrift`: the middle of a gap that leaves the pacing's minimum on both sides, outside the calm start, a squall's blow and the reef line, the extras' rule), on a lane within the flotsam lanes, both from its own dice. Rejected: rolling it inside `CrossingPlan._roll_extras`, which would add a draw before the waterspout's and the sargassum's and move them on every crossing. Rejected: appending it as a late beat (`append_late`), which keeps every index but would push the stern line's blood sharks past the late list's cap on clients. Placed before the cutter, the Strait and the tiger, their windows clear it by their own rules (the cutter's window holds no other beat; the tiger clears lane beats near her pass); a plan that lost it that way sets no flag, so a later crossing may still meet it. The price is that those passes seed their dice from a plan that carries one more beat, on the 5% of crossings that meet the bale.

### D4. Taking it is a deliberate hold from the deck
A rider aboard takes it with the grab hold every piece has (`grab_hold_s`). A swimmer's touch, which takes every other piece, does not: a heavy bale is not hauled from the water by brushing past it, and the choice stays one a player makes. Taken, it goes into the taker's bag like any item piece (no free slot or over the 30 weight limit: it keeps floating and can still be taken), `set_piece:the_bale:agarrado` is set on the host and every rider reads «¡Subieron el fardo! El dueño lo va a venir a buscar.» for 3.5 s: the warning the smugglers' arrival answers. As it comes on the sea every rider reads «Viene un fardo flotando, envuelto en nailon negro... Eso tiene dueño.» for 3.5 s. Left, it drifts past with no line: "Leave it: nothing". Both lines sit among the crossing HUD's extras (after the beats' warnings), and fit two rows of 40 glyphs.

### D5. The bale: heavy, unopened, useless
`fardo`: "Fardo" / "Bale", stack 1, weight 5 (a sixth of the bag), no use, `spawn_weight` 0, `trade_value` -1, never laid by a chain, POI or layout. Its words never say what is inside («Lo que tenga adentro, mejor ni preguntarlo»). Its weight is the cost of carrying the gamble; its only worth is what its owners give for it.

### D6. Its owners are a second smugglers crew
`lancheros_del_fardo` ("Los del fardo" / "The bale's owners") is a standing NPC with its own smugglers file, served by the built `SmugglersKeeper`. Three new `SmugglersData` fields, empty on the run's own smugglers so they work as before:
- `comes_for_flag`: a crew with one turns up only in a run where that run flag is set (the bale taken), instead of rolling `chance`;
- `met_flag`: set on the host when they leave after meeting the party (paid, robbed or lost everyone, or dawn after being seen); with it set they never turn up again;
- `price_item`: the deal's price is one of this item instead of everything carried.
Their spawn rule names no chain, layout or band and stands them on the beach (`stand_terrains` BEACH), from island 1, with no limit a run (`max_per_run` 0): they stand on every island the party reaches after the bale was taken (the drawn coast cay too; the buoy has no beach, so they find nobody there), until they have met the party. Hidden by day, ashore by night (the file's phases), as the smugglers are. A party that hides all night, or leaves by day, meets them on the next island: they come looking. Rejected: using the run's own smugglers, whose roll, far beaches and one island a run would have to bend to the bale; two crews in one run is rare (30% of runs times a taken bale) and they are different people with a different reason.

### D7. Rob or trade, by the smugglers' rules
The roll is theirs: seen (5 tiles, never a hidden player or one under water), the island's roll says the deal or the robbery, half and half; a Músico in the party, or El Chino along, always gets the deal. On the deal the price is the bale (`price_item`): a talk hears the offer, and a second talk from a player carrying it hands over one bale and nothing else: their tow flag `fardo_tow` (cut 0.6, at least 60 s left, the smugglers' numbers, read by `LancheroTow` as every smugglers file's) tows the next crossing, and they shove off. A talker without the bale hears that without it there is no deal and loses nothing; they still leave at dawn. The robbery is the built one, and takes the bale with everything else. Rejected: a trade that pays goods instead of the tow; the tow is the smugglers' one trade in the game, and a party that kept the bale through a night earns the long tow without paying everything for it. The gamble: half the time the bale buys a free long tow, half the time it costs everything carried, unless the party hides, runs, or brings a Músico or El Chino.

### D8. Their arrival is told
When a crew's boat comes ashore (the role's ashore turning true) and its talk has lines for `arrive_notice`, every player on the island reads it as a HUD notice: «Una lancha sin luces varó en la playa. Vienen por su fardo.». The run's own smugglers' talk has none, so their arrival stays silent as built. A party warned at sea and again at nightfall can choose to hide, run, keep the bale in hand or send the Músico.

### D9. Every peer
The bale's beat is part of the plan the host sends, so every peer and a joiner draw it. A client's grab hold is completed on the host (the built GRAB point). The taker travels in the crossing's play state (`fardo`, as `bottle`), so every peer shows the taken line from when it learns of the take; the taken map hides the piece. The owners show, call, leave and are hidden through the smugglers' messages; the arrival notice is one more RPC from the host to every peer, and a joiner after it gets the crew's ashore state with no line.

### D10. The run bot leaves it
The attentive bot takes every piece within reach; it skips the bale, and the swimmer's touch rule keeps a bot in the water from taking it. It is not taught the smugglers, and a choice whose cost is everything carried would only measure the bot's ignorance. Its crossing note says "bale adrift" when the plan carried one. So the bands measure the crossing with the bale's beat in it.

### D11. Bands
Measured with `run_bot_table` on the shipped journey in frozen worktrees, this change (36eababf) against its base (the Gulf Stream, `la-corriente`), the same seeds: careful (attentive, sight 11) seeds 1–20 10 → 10/20, four players seeds 1–10 4 → 4/10; all 30 runs identical to the base (path, end, cause and game seconds). The bale floated past on 4 of the 168 crossings sailed (3 careful, 1 four-player; never a final crossing or a swim), the bot left each one (D10), and the runs that met it came out as on the base, so the extra beat changed nothing the bot met after it (the risk named below). So the bands measure only that the bale costs nothing when left; what it costs when taken is a choice the bot is not taught. Nothing tuned.

## References

- **Shattered Pixel Dungeon, `CorpseDust.java` (`doPickUp()`, `DustGhostSpawner.act()`)** — borrowed: picking the thing up is what calls its pursuers, and handing it to the one who wants it ends the trouble with a reward (the Wandmaker's wand). Rejected: pursuers that keep spawning, faster, while it is carried; the owners come once, by night, on the islands after the take, and losing the bale does not call them off (they cannot know).
- **DCSS, `_get_orb()` (`items.cc`) with `orb_pickup_noise()` and `start_orb_run()` (`orb.cc`)** — borrowed: the take announces itself, so the player knows a hunt has begun (the taken line). Rejected: the dungeon's escalating answer; one crew comes, and stealth or a trade is enough.
- **Brogue CE, the "Rat trap" key vault (`blueprintCatalog_Brogue`, `GlobalsBrogue.c`)** — borrowed: the reward triggers its own ambush, and leaving it costs nothing. Rejected: the ambush firing at once; the bale's price comes later, on land, at night, where hiding and distance are real answers.
- **Don't Starve Together, [Naughtiness](https://dontstarve.wiki.gg/wiki/Naughtiness)** — borrowed: one deed at one moment summons a visitor who comes for you later, somewhere else. Rejected: a hidden tally of many small deeds; here one clear choice, named on the screen.
- **DST, [Sunken Chest](https://dontstarve.wiki.gg/wiki/Sunken_Chest)** — borrowed: salvage met at sea that is heavy to haul. Rejected: winching and opening it; the bale is never opened.
- **`los-lancheros`** — reused whole: the smugglers' sight, roll, deal, robbery, tow and boat.

## Risks / Trade-offs

- A crossing that meets the bale seeds the cutter's and the tiger's dice from a plan with one more beat, so their side may differ there (D3); measured in the bands.
- Two smugglers crews can meet one party in one run; rare, and each is its own crew with its own words.
- A party that drops the bale still meets its owners; on the deal they get nothing and leave at dawn. That is the price of losing someone else's bale.
- GUT holds the piece off, so the existing crossing tests never meet it; its own tests pin it.
