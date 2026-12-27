# 90 Millas — Bestiary

Every threat, with lore, behavior spec, numbers for the first balance pass, and the reference-game behavior it adapts. Creatures are `.tres` resources; behaviors are state machines in `game/scripts/ai/`.

Difficulty scales by **distance** (islands 1–2: coast, 3–4: mid, 5: far, 6: final) and by **party size**, the living, connected players when the island is set up (patrols +1 per 2 players, spawn rates ×1.2 per extra player).

**Cut creatures bleed** (`la-herida`, 2026-12-13). A weapon's hit status works on creatures too: a landed broken-bottle blow that does not kill leaves the creature bleeding 1 health a second for 10 s (the rate per status lives in the fight's tuning). The drip is no blow: no flash, no new turn on anyone, and it runs while the creature is netted, asleep or fleeing. A new cut keeps the longer time and the stronger rate, never adds them. Bleeding to death is a kill like a blow's: loot, the run's count, the puff. Every peer draws red drops falling off it while it bleeds; a boss bleeds like the rest.

---

## Sea

### Reef shark (*tiburón de arrecife*)

**Lore.** The reef sharks of the cays have learned that rafts mean food: not people, but the fish guts and bait that fall off them. They are curious, not evil. Blood changes that.

**Behavior.** `patrol → investigate → circle → strike → retreat`
- Patrols deep water (≥2 tiles from shore). Investigates splashes within 8 tiles.
- Circles a swimmer for 6–10 s. Strikes only if the target is **bleeding** (a coral cut, an urchin, a moray's bite; not a crab's pinch, nor raw fish in the bag) or if energy < 20 (slow swimmer). Otherwise loses interest.
- After a strike (25 damage + bleeding) it retreats 4 s, then circles again.
- Bleeding drains 0.1 health/s and ends 120 s after the latest wound, never taking the last point (GAME_DESIGN §4); sábila stops it at once. A swimmer who waits it out in the shallows is no longer a target.
- One off the sandbar and the coast cay; three round a reef, four on island 5 (a reef or the shipwreck), where the tiger shark boss comes on top of them.

**Counters.** Bandage cuts before swimming. Stay in shallows (≤1 tile). A spear hit while its fin is up (its tell) sends it away for 15 s and it leaves the striker alone that long (built in `el-hocico`, 2026-12-11); any other hit only turns it on you.

**At sea.** On a crossing a rock that passes over a swimmer is a coral cut: −15 health and bleeding, which makes that swimmer the shark's first choice. Swim out of the rock's lane, or stay aboard. A shark pass is told 5 s ahead: its fin circles 1 tile off one side of the vessel ("¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!"). A rider aboard who holds interact on the fin for 1 s before it strikes shoos it off, and it bites and hits nothing; a tired or bleeding swimmer can climb aboard in those 5 s instead. Unshooed, it strikes as before (`crossing-gameplay`).

**Reference.** DCSS sharks frenzy when their target is wounded; Brogue's eels only attack from water.

---

### Moray eel (*morena*)

**Lore.** Lives in reef holes and lobster traps. Ramón has lost two fingers' worth of patience to them.

**Behavior.** `hidden → strike → retreat` (built in `la-morena`, 2026-12-11). Hidden in a hole in the reef's shallows; bubbles over the hole are always drawn. A player who is not creeping and comes within 1.25 tiles makes it rise over 0.7 s (the tell); if they are still in reach it bites once (15 damage + bleeding), then hides for 20 s. 20 health; one raw fish when killed.

**Counters.** Creep past crouched, walk the long way, or step back during the tell; jab the hole with the spear first (a sneak hit kills it unseen).

**Reference.** Brogue's submerged eels.

---

### Barracuda school (*picúas*)

**Lore.** Fast silver knives. They hit anything that flashes.

**Behavior.** `mill → dart → back → scatter` (built in `las-picuas`, 2026-12-11). A school of 4–5 (one more from stage 4) spawns together in the reef shallows and channels and mills round its spot. Any player in the water within 5 tiles who carries a **shiny item** (SHINY tag: mirror, lure, broken bottle, sunglasses, coin) is darted at: 4 damage a bite, no bleeding, then a 0.7 s back-off and again. A shiny item lying in the water within sight is a decoy: the school mills round it and bites nobody. Struck, a fish turns on the striker. Once 3 have died on the island, the rest scatter for good. 4 health, 4 tiles/s; one raw fish each.

**Counters.** Leave shiny items on the sand before you wade in. Throw one into the water away from you as a decoy. Kill three and the school breaks.

**Reference.** Brogue jackal packs (fast, weak, swarm).

---

### Portuguese man o' war (*agua mala*)

**Lore.** The blue balloon that every Cuban kid has been warned about. It is not a jellyfish; it is a colony. That does not help when it stings.

**Behavior.** `drift → rest` (built in `la-aguaviva`, 2026-12-11). Drifts slowly through the reef shallows (0.35 tiles/s), wandering, turning back off the shore, never more than 6 tiles from where it spawned (twice that in the trade wind). A player in the water who touches it: 8 damage and **Picao** (stung) for 30 s, thirst ×1.5. Then it rests 6 s with its threads drawn in. 2 health: one blow kills it, and a bare hand (a stick counts as one) is stung for it. The trade wind carries it to the lee, and the falling tide leaves it on the sand, where it still stings a bare foot (`el-agua-mala-en-la-orilla`, 2026-12-22; tire sandals step on it). No paralysis: alone in the water there would be no answer to it.

**Counters.** Look before stepping in shallows (a blue float with a pink crest). Pop it with a knife or a spear; never with your hand, and a stick of driftwood is no better (`lo-armado-cumple`). Aloe takes the sting away (`aloe.tres`).

**Reference.** Floor traps in SPD and Brogue; here they drift.

---

### Tiger shark — reef chain boss (*el tigre*)

**Lore.** Four meters, one eye, a lobster-trap float tangled in its tail from 2009. Ramón calls it *la jefa*. It has sunk two rafts this season.

**Behavior.** Hunts the reef around the shipwreck island while you salvage the wreck. Unlike reef sharks, it does not need blood: it circles anyone in deep water for 6 to 9 s, strikes, pulls back 20 s and circles again. 60 damage. One thing drives it off, for 2 minutes: a hit landed while its fin is up, with any weapon.

**Built (`el-tigre`, 2026-12-11).** On the run's island 5 only. 300 health; any swimmer in deep water is circled and struck (60 + bleeding, 1.6 s tell). A hit landed during the tell drives it out to sea for 120 s; under half its health its circles are half as long. While it hunts, a raft that launches within 14 tiles of it is followed out once: early in the crossing its fin comes like any other, and takes 25 integrity unless a rider shoos it (`la-jefa-avisa`). A boss bar names it near it. It can be killed, slowly (6 raw fish).

**How you beat it.** You do not have to kill it. You get the outboard out of the wreck in three dives while it circles, and leave. **Built (`la-sala-de-maquinas`, 2026-12-22):** each dive that counts in the freighter's engine room calls it there for the rest of the stay, and it comes at twice its speed until it is there or has somebody to circle (`cada-cual-en-su-cubierta`: `called_speed_mult`); it does not fit within two tiles of a bulkhead, so the diver waits against the wall.

**Reference.** SPD's boss floors are set pieces with a trick; Brogue's "machines".

---

### Sea crocodile (*cocodrilo americano*)

**Lore.** The American crocodile lives in the brackish mangroves and does not care about borders. The old one in the mangrove chain is five meters and has a nest on the repairable boat.

**Behavior.** `submerged → lunge → death roll`. Invisible in still brackish water (no ripples). Lunges at anything within 2 tiles of the water edge at night or in fog: 40 damage and **grab**: the player is dragged one tile per second toward deep water; teammates must hit it (any weapon) three times in 5 s to make it release. The grabbed player can always mash to escape, solo or not: 50% chance per second, rolled first, and only a failed second costs 10 health. If the drag reaches deep water it death-rolls: 20 damage and bleeding, then it lets go.

**Built as (`el-cocodrilo`, 2026-12-22).** One or two on every mangrove key, sunk against the bank of an inland channel or pond, 10 tiles clear of El Viejo's skiff. 1 s of tell, 40 damage, then the drag down its water: the roll (20 and bleeding) comes in deep water or after 6 s, whichever is first, because most channels are far from the sea. A second without a mash costs nothing. It lets go in place of anything that would leave 15 health or less. By day it lunges at nobody, unless there is fog (`la-neblina`); a crouched player and one in a lit fire's light are left alone; a crab or a fish thrown within its 2 tiles is eaten first, and after any lunge it stays down 30 s. 90 health, 2 raw fish.

**Old crocodile (mangrove boss).** 80 damage and no grab (`el-viejo`), needs 6 hits, and it guards the boat. One tuning for every party size. Trick: it leaves the nest at dusk to hunt. Players have 90 s to work on the boat before it swims back; or feed it a whole cooked crab pile (5) and it sleeps for a full night. The skiff's hint, read 12 tiles away, names it and its hour (`el-viejo-avisado`, 2026-12-22).

**Counters.** Avoid still water at night. Throw a crab to see if it lunges. Travel in pairs in the mangroves.

**Reference.** Brogue bog monsters (submerged grab).

---

## Land

### Land crabs (*cangrejos*)

**Lore.** The beaches crawl at night. In Cuba the blue crabs cross the roads in March and the cars crush thousands; here they get even.

**Behavior.** Spawn at night, 6 on each beach (more with a bigger party); none on the rocky key, the storm key or the final approach. Fast, 6 health (la-pelea: a fist takes two hits, a knife one; it drops one raw crab), 5 damage pinch (it never bleeds), at most 3 pinches a crab a night (`tuning-pass-1`: then it runs off and leaves players alone, so a beach's six crabs cannot kill a healthy player who stands still), and never a player the patrol's squad holds. Their real job is **theft**: any stash not in a sealed container loses 1 food item per crab per minute. They flee from fire light, and from a chismosa's, a torch's or a flare's (`lo-armado-cumple`). They never climb a ship's plates (`cada-cual-en-su-cubierta`, 2026-12-22: `shunned_terrain`): the freighter's galley no longer draws a whole shore's crabs into her one way out, and a player aboard has only her rats to mind. Nor the water, of any depth (`al-agua-no-se-meten`), nor a beached raft (`la-balsa-es-refugio`, 2026-12-23): whoever stands in either is not pinched, and food there is left alone.

**Counters.** Seal caches (a tied bundle, a cooler, buried). Keep a fire or a lamp lit. Stand in the shallows or anywhere on the beached raft. Hunt them: they are food (cook them, raw crab is 30% poison).

**Reference.** SPD sewer crabs; the theft is from Brogue monkeys.

---

### La cangrejera — the night raid (*cangrejos coloraos*)

**Lore.** Every spring the red crabs come down from the monte to the sea by the million and nothing stops them, not the road, not the cars. A cay has its own small version, every night, and you are camped on the road.

**Behavior** (`island-threats`; numbers in `game/resources/threat_tuning.tres`). From island 2 on, one nest (*cangrejera*) per island, dug in the scrub away from the landing. Each night, 20–60 s after dark, a wave comes out and stands at the nest for the warning ("¡Ahí vienen los cangrejos!", 24 s, 3 s less per ramp stage, never under 12), then marches: per player 2 on island 2, then 4, 5, 6, 7 by stage, three quarters for players standing together. A raid crab walks 3 tiles/s, bites for 3 after a 1 s windup, takes one food you carry or one from the ground and carries it home, and leaves after 2 bites. The wave goes home after 90 s or at dawn. The nest grows: +2 crabs per night you stay, up to 3 nights. The nest shares the interact button with what lies beside it: the nearest wins (`la-cangrejera-no-tapa`, 2026-12-22).

**Counters.** Stand in the shallows or anywhere on the beached raft: they never enter water or climb the raft. A lit fire keeps them out of its light (and shows you to the patrols); since `fire-anywhere` a *fogatica* (2 driftwood, 1 dry grass, held on the ground) is that fire on the reefs too, for 150 s, fed 1 driftwood at a time, and they come once it dies. Carry no food: they cross the island for what you carry, not for what you ate. Walk away: they are slower than you. By day, kick the nest in (3 s, 15 energy): it pays a raw crab or more and sets the growth back to nothing.

**Reference.** DST hound waves (announced, per player, growing) and spider dens (a home that grows); the carry-home theft is the Brogue monkey again.

---

### Seagulls (*gaviotas*)

**Lore.** They were here first and they know it.

**Behavior.** Two nest in each of the sandbar's two nest palms and by day go for loose food within 8 tiles of the nest; elsewhere they come out of a stirred colony (the rocky key's cliffs, or half the islands with beach or dune from the second on). Swoop: steal one loose food item, from the ground or from the first slot of a player's bag that holds one, and fly off for 30 s, then come back to the nest. It robs players on land, not swimmers (`creatures-ai`, owner-confirmed 2026-11-08); food tied in a bundle is safe, and shooing it from up close sends it off (`la-gaviota-de-verdad`, 2026-12-22). They hurt nobody: a colony stirred up by quick steps or noise near its eggs sends 2 gulls after your food and screams, which a patrol hears within 12 tiles. On the lighthouse key a pair nests beside the keeper's old garden and goes for its fallen mangoes and sea grapes (`las-gaviotas`, 2026-12-15).

**Counters.** Cover food. Shoo them from within 2 tiles with the interact button (they flee 30 s). Egg raids are worth it: 6 eggs at the rocky key's colony, 3 at the coast cay's rookery. Carrying the *Pluma de galleguito* keepsake, no gull takes what you carry; food on the ground they still take.

**Codex line.** "El mismo que te robó el cangrejo en el primer cayo. Ahora quiere que lo lleves." / "The same one that stole your crab on the first cay. Now it wants a ride."

**Reference.** Brogue monkeys (steal and flee).

#### The final passenger (*el galleguito*)

The same species, the laughing gull Cubans call *galleguito*, and the same attitude: on the islands it steals your lunch, and at the end it steals a ride. It is a separate creature (`galleguito`) so the island gull's spawn rules stay untouched. Its story is invention, inspired by one unverified anecdote and the gull's real habits (`docs/LORE.md` §8).

- **Spawn.** A crossing rule on the final chain family at chance 1.0, once per run: it appears on the crossing out of the final island, every run. It is a creature, not a set piece.
- **Behavior.** `perch_ride`. As the party pushes off, it circles twice and lands on one player's head and stays for the whole crossing, turning when the player turns. Shooed (interact), it hops to another head, or in solo circles and lands again. If its player falls in, it lifts off and waits overhead. It ignores sharks, searchlights and squalls. At the beach it hops off first and walks up the sand ahead of everyone.
- **Small effect, never a survival lever.** Each player who sees it land gets +10 morale, once per run; solo and co-op get the same per-player bonus (shore birds mean shore). Once every 60 s it has a 50% chance to take one *held* food item from the player it rides (never from inventory), and it does not fly away after; on a 60–120 s crossing that is at most two snacks. It never changes speed, drift, threats or the outcome.
- **The pick.** In co-op the host picks the player holding the most food items, ties broken by the run seed, and rolls the theft; clients only send the shoo. In solo it picks the solo player. A *Pluma de galleguito* holder is never robbed.
- **Lines.** "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa está cerca." · "Una gaviota se me sentó en la cabeza como si tuviera visa." · the theft: "¡Oye, esa galleta era mía! ...Bueno. Peaje es peaje." · "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte." (soft: "¡Me ensució el galleguito!..."). The endings carry its line (`GAME_DESIGN.md` §13).

*Built in `el-galleguito` (2026-12-16) with the numbers above, on the perch ride of `creature-perch-ride`: it rides out of the final bar or the buoy on every run, lands on the rider carrying the most food in the strip and takes from the strip's first food slot, so food tied up in a jaba or a cooler is safe. Its lines are data on the creature (a "Perch ride" group on `CreatureData`) and every peer shows them over the player who says them, as the spoken meter lines are: the player it first lands on says "Una gaviota se me sentó en la cabeza como si tuviera visa."; the first teammate in sight answers 2 s later with "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa 'tá cerca." (alone, nobody does); the robbed player says "¡Oye, que eso era mío! ...Bueno. Peaje es peaje." (no galleta exists, and what it takes is any food, so the line names none); and its rider says the dropping line after 40 s on their head, a line only, with no effect. Its frames are the island gull's cells, standing on a head and spread-winged in flight; a black hood waits for an art pass. Its walk up the beach is the endings' line and picture, not a move of its own.*

---

### Mosquito cloud (*los mosquitos*)

**Lore.** The mangroves at dusk. There are no words.

**Behavior.** A gas-cloud area that spawns at dusk on mangrove and sandbar tiles. Inside: energy −2/s, morale −1/s, no damage. Drifts with wind. Dispersed by smoke (fire with green leaves) for 3 minutes.

**Counters.** Keep out of the brush at dusk, get in the water, or stand in a lit fire's light (which patrols see).

**Reference.** Brogue and DCSS gas clouds.

*Built in `la-plaga` (2026-12-13) over the brush of the sandbar, the coast cay and the reef at dusk: one or two clouds of 3 tiles, 0.5 energy and 0.5 Ánimo a second, no damage, kept off by the water and a lit fire's light, halved while a fire burns, gone at night, and not drifting. `los-mosquitos-del-manglar` (2026-12-15) adds the mangrove: one cloud at dusk over the hardwood hammock, on the hammock POI's anchor.*

---

### Fire ants (*hormigas bravas*)

**Lore.** The mound you stepped on while looking at the horizon.

**Behavior.** Static mounds on dunes; stepping on one gives **burning** 10 s (3 damage/s, speed −30%).

*Built in `lo-que-se-pisa` (2026-12-13) as venom instead: 2 damage and poison draining 10 health over 20 s; a noni ends it, aloe does not; tire sandals negate it.*

**Reference.** Floor traps.

---

### Manchineel (*manzanillo*)

**Lore.** The most dangerous tree in the Caribbean. The Spaniards called it the "little apple of death". It looks like a nice spot for shade.

**Behavior.** A tree. Standing under it in rain: burning 10 s. Eating its fruit (unidentified "fruta verde"): 50 damage over 60 s and thirst ×2. That is poison: a noni ends both (`lo-que-dice-la-tarjeta`). A *Médico* identifies it on sight; anyone else learns the hard way, once per run.

**Reference.** Unidentified potions in SPD/Brogue.

**Built** (`el-manzanillo`, 2026-12-13): `manzanillo_arbol` on the brush of half the coast cays and reefs; in a squall its sap gives Quemao (the guao's burn: 5 health over 10 s from the last second under it), which aloe cures.

---

## Human

### Guardacostas patrol boat (*la lancha*)

**Lore.** Twelve-meter patrol boats out of Mariel and Matanzas. The crews are kids doing service and one sergeant who has done this for years.

**Behavior.** `route → spotlight → alert → chase → board` (built: route, spotlight and alert by `guardacostas-stealth`; the chase and the squad by `guardacostas-capture`)
- **The loop.** It runs round the whole island, 4 tiles outside its convex hull. Each 3-minute period has three parts:
  - 20 s as a light on the horizon;
  - a 100 s lap that starts and ends at the windward (east) end;
  - out of sight for the rest of the period.
- **Numbers.** One boat on the sandbar, one or two on the coast cay, the same on a mangrove, reef or rocky key three times in ten, plus one per 2 players. Experiencia adds 10 s per level to the period. A squall keeps it in port.
- **Night: the searchlight.** A 60° cone, 10 tiles long, sweeps back and forth at 30°/s over a 120° arc facing the island.
- **The spot meter.** A player lit and not hidden fills it 1 s per second; otherwise it drains 0.5 s per second. At 2 s the player is **spotted**, plus 1 s per Stealth level, up to +3.
- **Spotted → alert.** The boat stops and the loudhailer calls out. The light locks on the player while they stay visible within 10 tiles. Once they hide or get away, it sweeps their last known position for 20 s, then the boat resumes its lap.
- **The chase.** A spotted swimmer in deep water is chased at 2× swim speed (6 tiles/s), through deep water only, and hauled aboard after 2 s within 1 tile (the count resets when they get away). A dive, the shallows, a 10-tile gap or reaching land breaks it; the boat then searches as usual and heads back to its loop. A swimmer who reaches land brings the shore squad. Nobody can free a swimmer hauled aboard.
- **The landing.** An alert whose cause is on land (a player spotted ashore, smoke or noise) docks the boat where it is, if no squad is ashore on the island: its dinghy rows a **shore squad** to the beach nearest the boat at 2 tiles/s. While docked, its light follows a player it sees and otherwise sweeps round the squad's last known position. It resumes its lap once the squad is back aboard.
- **Other triggers, while the boat is in sight:**
  - **Smoke:** a lit fire within 2 tiles of the sea at night, never one under a roof; or any lit fire within 6 tiles of the sea by day. Once per fire per lap.
  - **Noise:** radius 8 tiles or more, when the boat is within that radius.
  - **Water:** a swimmer within 6 tiles of the boat is spotted at once, unless diving.

**Counters.** Learn the loop, and cross right after it passes. At night:
- crouch in brush (hidden);
- stand in mangroves or under a roof, the hut or the observation post (hidden in any posture);
- dive (hidden for 5 s).

Light night fires inland or in the hut, and put fires out while the horizon shows a light. Fog makes the searchlight useless. Stealth skill lengthens the spot time.

**Reference.** Brogue stealth range and noise system.

---

### The six o'clock launch (*la lancha de las seis*)

**Lore.** A border guard launch on its way somewhere else. It passes the lighthouse key at six every morning, its searchlight still on from the night, and its crew has no orders to land.

**Behavior.** `horizon → one lap → away` (built by `la-lancha-de-las-seis`, 2026-12-15). One on every lighthouse key, standard or dark, whatever the party's size; no other island has it.
- **The pass.** On the horizon at 06:00 for 15 s, then one 45 s lap on the patrol boat's loop (4 tiles off the island, 3.6–3.9 tiles a second) with its searchlight on, then away until 06:00 the next day. It never comes into sight unannounced: a party that lands, or a squall that lifts, in the middle of its lap sees no pass that day.
- **What it sees.** In its lap, what the patrol boat sees: its lit cone (60°, 10 tiles, sweeping 30°/s over 120°) fills the spot meter, a swimmer within 6 tiles is seen at once, a fire within 2 tiles of the sea that is under no roof (dawn counts as night), a noise of 8 tiles; a launch only in its light. No flare turns it. Away, it sees nothing, launches included.
- **It never stops.** A sighting is a report: once a pass the loudhailer calls it in by radio ("Lancha 26 a base: movimiento en el cayo del faro. Continuamos el recorrido."), the boat goes on round, and every player reads that the cutter will be waiting. No lock, no search, no chase, no squad.
- **The radio.** The next crossing launched meets the cutter, as the crossing out of the coast does, whatever act it closes, and the report is spent. The final crossing keeps the Strait's own last cutter.

**Counters.** At dawn get under the keeper's roof or crouch in the scrub, stay out of the water, put out a fire on the shore, and set off before six or after the pass. If it saw you, the cutter is the known one: tie down, or paddle to the dark side of its beam.

**Reference.** DST hound waves (a threat on the clock, announced before it comes); SPD's alarm trap (seen in one place, paid for in another).

---

### Shore squad (*los guardias*)

**Behavior.** Three soldiers land by dinghy from the patrol boat and search for 3 minutes. They do not fight.
- **Points.** Every lit fire, nearest the landing first, then the last known position (where a player was last seen: where they hid, or left the light's 10 tiles or a soldier's sight), then a random walk between land cells. A soldier stands on a point for 3 s and finds any hidden player within 3 tiles of it. A newer last known position goes to the nearest free soldier.
- **Sight.** A cone ahead of each soldier: 8 tiles and 120° by day, a 6-tile, 60° flashlight at night. It fills the same spot meter as the searchlight; hidden players are never seen, and fog blinds them. A spotted player is chased at 6.5 tiles/s (walking: 3), faster than a run, while they stay visible within the cone's length. When it loses them, the soldier searches where it last saw them.
- **Capture.** A 1 s touch within 1 tile captures a player; the count resets when contact breaks. Downed and dropped bodies are never targets. A captive cannot move or act (quick chat still works); the soldier leads them at walking pace (2 tiles/s) to the dinghy on the landing beach, where they sit. A free teammate who holds interact for 1 s on a captive, while no soldier is within 3 tiles, frees them; a soldier coming back cancels the hold.
- **Leaving.** The squad leaves when its 3 minutes are up, but never sooner than 60 s after its latest capture; at once when no free player is left on the island, or when a squall comes. The soldiers walk back, call their give-up line, and row out with their captives.

**On capture.** If everyone is caught (a solo player always is; downed and dropped teammates go along): *La captura* scene with Rodríguez (see `CHARACTERS.md` and `GAME_DESIGN.md` §9). If the squad leaves with captives while someone is still free, the captives are **taken**: out of play like a rider waiting on the next shore, with every item gone but their keepsakes (their secret items stay on the landing beach). A minute later the boat has no gas to take them further and they are set ashore again on the landing beach, having drunk, the bag empty but for a jabita of two milordos and a compote the first time on each island (`sin-gasolina`), once a friend is on their feet on the island with no squad or raid about. If the party leaves first they land with it on the next island. Until then they join a later whole-party capture.

---

### Guardacostas cutter *Tiburón 3* — coast chain boss

**Lore.** The big one. Rodríguez's ship.

**Behavior.** It waits on the crossing out of the coast cay (the second one), called as the raft leaves and again 8 s ahead. Its beam sweeps for 10 s and spots the raft only while a rider aboard is untied and in the light. Spotted, the raft has 5 s to paddle past the beam's reach, on the side away from the cutter, or it is rammed. Escape by: tying down, paddling to the dark side, or fog, in which it sees nothing. Caught = *La captura*.

### The American cutter (*la blanca*)

Built by `la-avioneta` (2026-12-22). Met only when the patrol plane saw the party: the next crossing, whatever its act, has it in place of Rodríguez's cutter, never beside it, and never on the final crossing. It moves, sweeps, chases and rams as *Tiburón 3* does, so tying down, paddling to the dark side and fog all work the same. Being taken by it plays the lieutenant's scene: the party is fed and handed back to the island before.

---

## Weather as a threat

| Event | Effect | Counter |
| --- | --- | --- |
| Squall | Raft −30% integrity, fire out, 2 minutes | Tie down (rope), beach the raft |
| Scorching noon | Heat ×2 in direct sun from 10:00 to 16:00, while the calm lasts | Shade, swim in shallows |
| Fog | Built (`la-neblina`): 8 tiles of sight for 2 minutes; islands and binoculars useless; sharks at sea hunt by blood only; no patrol sees you | Wait; or launch in it, with an eye out for rocks |
| Rip current (reef shallows) | Not built: no current pulls anybody in the shallows. In deep water a swimmer with no energy left drifts 1 tile/s east | Turn back before the energy runs out |
| Hurricane — storm-key boss | Built (`el-ciclon`): warned at the landing, 150 s later 240 s of dark and rain; the wind pushes anyone out in it a tile a second west and takes 0.5 health a second, the sea climbs three rings and falls again, fires go out, stills and rain catchers are taken, an untied raft is smashed; the sea is closed until it passes, then the wreck field lies three times as full; the album keeps it once it blows and the libreta writes it after 10 s watched from shelter | Get under the family's roof or into a pit dug by hand in the dune; tie the raft down (2 rope, 3 s) and lose a quarter of it instead of all of it |
| The Florida Straits — final boss | Gulf Stream, a squall, a patrol, sharks, by day or by night as the party leaves. Every system at once | Everything you learned; the lighthouse beam if Caridad lit it |

---

# Expansion — creatures 16–35

Added to reach reference-game density (~35 creature types). Each follows the same resource + behavior-id pattern; most reuse an existing state machine with different numbers.

## Sea (added)

| # | Creature | Chain | Behavior | Numbers | Counter | Lore line |
| --- | --- | --- | --- | --- | --- | --- |
| 16 | **Bull shark** (*tiburón toro*; built in `la-desembocadura`, 2026-12-14: 2 posted in the river within 12 tiles of the passenger launch, the mangrove's river mouth only; the reef shark's machine with three switches in its data: it strikes a swimmer who is alone, a noise that reaches it sends it off 20 s, and it patrols within 14 tiles of its post; no shore margin, so it comes up to the bank, and it keeps to water joined to where it swims; circles 4–7 s with its fin up through the last second, strikes for 30 and bleeding, pulls back 4 s; a spear hit in its tell sends it off 15 s, the sleeping bait puts it to sleep; 70 health) | Mangrove (the river mouth) | `patrol_circle_strike` but in brackish and shallow water, strikes without blood if you are alone (no other player or living companion within 5 tiles) | 30 dmg, speed 4 | Swim with someone (a companion counts); any noise that reaches it scares it off for 20 s, solo too | The only shark that comes up the rivers in Cuba. It does not care that the water is brown. |
| 17 | **Stingray** (*raya*) | Sandbar, reef flats | `static_hazard` buried in sand; stepping on it = tail strike | 10 dmg + bleeding | Shuffle (crouch-walk) in shallows, or sandals; the libreta's note, once written, marks them | Every Cuban kid knows the shuffle. Every tourist learns it. |
| 18 | **Sea urchin field** (*erizos*; built in `los-erizos`, 2026-12-13, in the reef shallows: 5 dmg + bleeding, once per 3 s bristle) | Reef flats | `static_hazard`, 2 or 3 patches apart from each other in the shallows (more with a bigger party) | 5 dmg + bleeding per step | Sandals (craft: tire + rope) or the long way | Black pincushions. The spines break off inside. |
| 19 | **Lionfish** (*pez león*; built in `el-hoyo-azul`, 2026-12-15: 5–7 posted on the blue hole's brackish ring, the reef's blue hole only; the urchins' `static_hazard` hanging in the water column, so it never moves and touches whoever is in the water within 0.55 tiles, swimming, diving or wading, never someone on the bank; 15 and a thirst drain ×1.5 for 60 s (the heat below), once a second, its spines up 4 s after a blow it lives through; 6 health, one spear blow from 2 tiles kills it; a raw fish) | Reef (the blue hole) | `static_hazard`, stationary in the water; venomous when touched | 15 dmg + thirst drain ×1.5 for 60 s, a venom: *Envenenao* while it runs, and a noni ends it (`lo-que-dice-la-tarjeta`) | Spear from 2 tiles; it is good eating (a raw fish) | Invasive, beautiful, and the reef's fault is nobody's. |
| 20 | **Remora** (*rémora*; built in `la-fauna-del-cruce`, 2026-12-14, from the third island's crossing on: clings beside the deck and takes a raw or cooked fish from whoever carries most every 2 min; a shoo within 2.5 tiles knocks it off. The `night_thief` variant at the fishing lines is dropped: no line or trap is ever left in the water on a crossing, so there is nothing there to steal from) | Any crossing | Attaches to the raft; `night_thief` variant that eats bait and fish on lines | Steals 1 fish per 2 min | Knock it off (interact) | It thinks the raft is a whale. It is not wrong about the smell. |
| 21 | **Jellyfish bloom** (*medusas*; built in `la-fauna-del-cruce`, 2026-12-14: a field of 2 tiles drifting past in calm weather, Picao on entry and 3 dmg/s inside, steer out of its lane. `detalles-de-la-fauna`, 2026-12-22: with a navigator aboard its side is called about 10 tiles before it comes into sight. The paralysis is dropped: the sting already slows and hurts, and a second frozen at the oar has no answer) | Mid/far crossings, calm weather | `gas_cloud` on water: a drifting field | 3 dmg/s + paralysis 1 s on entry | Steer around; Navigation sees it 10 tiles out | The sea turns pink and you stop rowing. |
| 22 | **Needlefish** (*agujón*; built in `la-fauna-del-cruce`, 2026-12-14: at night, each minute the stove burns aboard, 20% that it leaps at the fire and spears whoever is within 1.5 tiles of it. `detalles-de-la-fauna`, 2026-12-22: a lit torch or *chismosa* held aboard more than 1.5 tiles from the fire draws the leap, and it hits nobody) | Night, near lights | `swoop_steal` variant: leaps at light sources on the water | 10 dmg, 20% chance per minute a fire is lit on the raft | No fire on the raft at night; or a torch held away as a decoy | They jump at the lantern and sometimes at the face holding it. |
| 23 | **Sea snake** (*serpiente de mar*) | Far reefs | `hidden_ambush` in coral | 25 dmg poison over 60 s | Creep past it, or step back during its tell; a noni ends the venom, aloe does not | Striped like a warning. It is a warning. |
| 24 | **Hammerhead** (*cornuda*; built in `la-fauna-del-cruce`, 2026-12-14, from island 5's crossing on, but never with the dolphins, whose sea has no shark: circles the deck, stalks a rider in the water and strikes after 6 s with a 2 s tell, 40 dmg + bleeding, then backs off 8 s) | Far crossings | `patrol_circle_strike`, follows the raft for a full crossing, strikes only if someone falls in | 40 dmg | Nobody falls in | It escorts you. Politely. For ninety minutes. |
| 25 | **Sperm whale** (*cachalote*; built in `la-fauna-del-cruce`, 2026-12-14, from island 5's crossing on, once a run: surfaces beside the raft for 15 s, +20 morale once a run to each rider who sees it, then dives and its wake takes 10 integrity) | Far crossings, rare (5%) | Non-hostile set piece; surfaces, breathes, dives; wake rocks the raft | Raft −10 integrity from the wake | None; +20 morale to everyone who sees it | The first thing in days that was not trying to kill you. |

## Land (added)

| # | Creature | Chain | Behavior | Numbers | Counter | Lore line |
| --- | --- | --- | --- | --- | --- | --- |
| 26 | **Hutía** (*jutía*) | The thicket of the sandbar, the coast cay and the reef; the end of some tracks | Passive; flees; caught with a 1 s hold, or at once with the net or the snare; food 20 raw, 40 roasted | 4 health, speed 5 | Snare (rope + stick), in the hand or set overnight by its thicket, or the net in the hand; no fish trap catches one | The Cuban tree rat. Grandparents ate it in the 90s and will tell you how. |
| 27 | **Iguana** (*iguana*; built in `la-iguana`, 2026-12-14: 2–3 on the rock, dunes and scrub of every rocky key, the quarry too, and every storm key; at rest it faces a side and looks round every 4–8 s, and sees 5 tiles in front and just under a third of that behind, crouching players too; from 10:00 to 16:00 it basks with half its sight, speed and glances, so only a walker from behind at noon gets within a hand's reach; cornered against the water it turns at bay and bites (0.5 s windup), and runs again when a way opens; caught by a 1 s hold or at once with the net or the snare in hand, it gives a raw iguana that roasts into the cooked one; the libreta's note marks one while it basks) | Rock, storm key | Passive by day; bites if cornered; food 35 roasted, 20 raw | 10 health, 8 dmg | Approach from behind at noon when it is sluggish | The Bahamas kind. It has seen more rafts than you have. |
| 28 | **Feral dogs** (*perros jíbaros*; built in `la-jauria`, 2026-12-14: 3–5 posted within 4 tiles of the resort's generator shed, the storm key's hotel only, each den its post cell; by day, at dusk and dawn and all through the hurricane they lie at their dens, growl at a player within 5 tiles and drive off one within 2.5 with the pack; at night they prowl within 16 tiles, hunt an unsheltered player in sight (8 tiles; the one with fewest teammates within 5), circle them 3.5 tiles out and come in one at a time: a 0.6 s crouch (the tell), a dart at 1.6× for at most 1.5 s, a bite, then 1.5 s backing off, with a 2–3.5 s pause for the whole pack after each dart; at most 3 bites a dog between dawns; a struck dog backs off 4 s; two dead and the rest keep to their dens, cowed, for the stay; their own machine `pack_hunt`, not `pack_swarm`) | Storm key (the resort) | `pack_hunt` on land, 3–5; den by day, hunt at night; take meat from the hand or the ground and eat it 45 s with the pack lying round | 15 health, 6 dmg a bite, speed 5 | Fire's light, water or the raft (anywhere on her, `la-balsa-es-refugio`) end a hunt; meat in hand is taken instead of a bite; strike the one that crouches; kill two and the rest hide; a Músico's song calms them for its length and 30 s after. The family's key has no pack: read as "the family on the key feeds them" | Somebody's dogs from a boat that never came back. |
| 29 | **Sand fleas** (*pulgas de arena*; built as `jejenes` in `la-plaga`, 2026-12-13: one cloud of 2.5 tiles, three dusks in five, on the beach of the sandbar, the coast cay and the reef, gone at night, nothing to hit) | Sandbar, coast cay, reef; dusk | `gas_cloud` on sand, low | Morale −0.3/s inside; no damage | Off the sand, onto rock or into the brush, or a lit fire's light. The raft is no help: she lies on that same sand | They are not fleas. They itch like fleas. |
| 30 | **Boa** (*majá de Santa María*) | Lighthouse garden | `hidden_ambush` in trees; constrict | 10 dmg/s grab for 5 s; teammates hit twice to free; the grabbed player mashes to escape, 50% per second rolled before the damage, solo too | Keep to the path or go crouched; the libreta's note, once written, marks the brush it sleeps in | Cuba's only big snake. Harmless, she says. It does not feel harmless. |
| 31 | **Rats** (*ratones del barco*; built in `los-ratones`, 2026-12-16: 3–4 posted aboard the freighter on every shipwreck reef (by the hull before `el-casco-por-dentro`, 2026-12-22), on her sound decks, nesting where they stand; the land crab's `night_thief` by day and by night alike, never leaving; one food item lying within 6 tiles of the nest every 30 s, never a sealed tin of canned food; they wander only within 6 tiles of the nest and keep out of a fire's light; they keep three tiles off a player while they have somewhere to go, and leave the food at his feet for when he is gone (`cada-cual-en-su-cubierta`, 2026-12-22: `wary_tiles`); a nip of 3 for whoever walks up to one and stays, at most three a rat; a player holding the galley's caldero traps one within 1.5 tiles with a 1 s hold, and gets back what it carried) | Shipwreck holds | `night_thief` indoors, day and night | Steal food; 3 health | Seal food; the galley pot is a rat trap | Three generations born in the hull. They own it. |
| 32 | **Pelican** (*pelícano*) | Any beach from island 3 on | Passive; dives on fish you are reeling in | Steals the catch 30% | Reel fast; it is a tell that fish are there | He fishes better than you. Nobody argues. |
| 33 | **Scorpion** (*alacrán*; built in `la-cantera`, 2026-12-14, 4–6 under loose stones round the rocky key's quarry: drawn as a stone until it stings, sandals or not; out with its tail up for 15 s when it stings or is struck; a fist brings it out and the second breaks it, a blade at once; the album and the libreta count it once it is out; the boots are dropped: the only footwear is the sandals, and a sting from a worn item would have no tell) | Rocky key (the quarry) | `static_hazard` under rocks and in boots left out | 15 dmg + energy −30 | Shake out boots; a stick under rocks | Check your shoes. Check them again. |

## Human (added)

| # | Threat | Chain | Behavior | Counter | Lore line |
| --- | --- | --- | --- | --- | --- |
| 34 | **Jet-ski patrol** (*la moto*) | Coast, day | Fast (speed 8), loud (heard 20 tiles), short loop (90 s), no searchlight; spots swimmers in open water by day. Built in `la-moto` (2026-12-14): 60 % of coast islands, in port from dusk to dawn, spots a swimmer within 10 tiles, chases at 8 tiles/s and hauls them into La captura; a dive breaks the chase; nobody on land is spotted | Stay out of open water at midday; the noise is the warning | Two kids with sunglasses and a radio. They are bored. That makes them look harder. |
| 35 | **Smugglers** (*los lancheros*) | Far chains, night, rare | A go-fast boat; will carry you for everything you own, or rob you; 50/50. Built in `los-lancheros` (2026-12-14) as a standing NPC: 30 % of runs, on a far beach by night only; seen (5 tiles), the deal (two talks: all but keepsakes for a tow that cuts the next crossing by 60 %) or the robbery (4 s, all but keepsakes, unless you get 8 tiles away); they shove off after. Their go-fast boat lies beached beside them on the side of the water, shown only while they are ashore and gone with them (`creatures/lancha_lancheros.png`, 2026-12-15). **The bale's owners** (*los del fardo*, `el-fardo`, 2026-12-16): a second crew with its own file, served by the same role, that comes only in a run where the party hauled the bale aboard (`set_piece:the_bale:agarrado`; set piece 10, `ISLANDS.md`): on the beach of every island after (any chain, the drawn islands too; the buoy has no beach), ashore by night only, until they have met the party (`set_piece:the_bale:cerrado`). Their boat coming ashore tells every player on the island «Una lancha sin luces varó en la playa. Vienen por su fardo.». Seen, the same half-and-half roll and the same Músico or El Chino; the deal's price is the bale alone (a talker without it is told «¿Y el fardo? Sin el fardo no hay trato, mi hermano.» and loses nothing) for their own tow (60 %, `fardo_tow`); the robbery is the smugglers' own and takes the bale with the rest. A party that hides all night or leaves by day meets them on the next island | Negotiate with a Músico or El Chino present; or hide | Nine thousand dollars a head in Havana. Here the price is whatever you are holding. |

## Birds (added)

Four birds, one for each place a Cuban sees them from a boat. The first three are ambient: they follow the vessel for a morale bump and never threaten anyone. Nobody jokes about them at the expense of a person.

| # | Creature | Chain | Behavior | Numbers | Counter | Lore line |
| --- | --- | --- | --- | --- | --- | --- |
| 36 | **Galleguito** (*galleguito*, laughing gull; built in `el-galleguito`, 2026-12-16) | The final crossing, every run | `perch_ride`, see "The final passenger" | No health; +10 morale once per player; steals one held food item, 50% per 60 s | Shoo it (hops away); the *Pluma de galleguito* | A gull sat down on my head like it had a visa. |
| 37 | **Pajarito** (*pajarito*, small songbird; built in `el-pajarito-y-el-bobo`, 2026-12-16: 10% on a crossing that leaves island 3, 4 or 5 at dawn, settles on a corner of the deck for the whole crossing, and any noise on the session's bus that reaches it sends it off) | Mid and far crossings, dawn, 10% | `ambient`, follows the vessel; flies off at any noise | +5 morale to each player who sees it, once a day | Keep quiet | A little yellow bird fell asleep on the oar. Nobody talked for an hour so as not to wake him. |
| 38 | **Pájaro bobo** (*pájaro bobo*, booby; built in `el-pajarito-y-el-bobo`, 2026-12-16: 15% on any crossing past the first two islands, the final one included, settles on a corner of the deck and leaves once the weather is a squall; since `los-bobos-de-la-boya`, 2026-12-22, two also roost on the final approach's buoy) | Crossings, 15% | `ambient`, follows the vessel; flees once the weather is a squall | +5 morale to each player who sees it, once a day | None needed; it leaves on its own with the dark-line tell | A pájaro bobo climbed aboard. Doesn't pay, doesn't row, but at least he doesn't complain. |
| 39 | **Rabihorcado** (*rabihorcado*, frigatebird) | Reef and rock cays, 40% | `catch_thief` on the fishing catch, airborne only, never catchable; replaces the pelican where it spawns, so two catch thieves never stack | Steals the catch 20%, then flees | Reel fast | Doesn't swim, doesn't fish. Lives off taking from whoever works. That bird's a dirigente. |

The `ambient` machine is the songbird's and the booby's alone: the sperm whale has `surface_dive`, and the pelican and the rabihorcado share `catch_thief`. A forecast condition for the booby's early squall tell would need new code and is not proposed.

## Weather and environment (added)

| Event | Where | Effect | Counter |
| --- | --- | --- | --- |
| **Waterspout** (*tromba*) | Any crossing with a squall, about one in two | A moving column; raft −60 if touched; 20 s warning | Steer perpendicular |
| **Red tide** (*marea roja*) | Reef, 1 in 5 runs | Fish, oysters, lobster and conch are 60% poison for the whole stay; the water smells | Eat coconuts, crabs, eggs; waiting does not help, an island that is no reef does (built: `la-marea-roja`, every reef of the run, cooked fish too) |
| **King tide** (*marea viva*) | Sandbar, full moon | The whole cay floods for a half day; stashes wash away | Hang everything in the palms, or tie it in a bundle, which floats; climb |
| **Heat dome** (*el calorón*) | Reef islands and the crossing out of one | A day of scorching calm, over by dusk; thirst ×2 out of the water, in the shade too | Still + rain catcher; dig a shade pit |
| **Sargassum raft** (*sargazo*) | Crossings | A floating mat; halves the paddling for 12 s; hides a small fish bounty (2 raw fish, which a rider pulls out as it catches) | Paddle round it, or take it for the fish |
| **Lightning** (*rayos*) | Squalls | Strikes the tallest point (mast, palm, you) | Lower the mast; stay low (built: `los-rayos`, 2026-12-14, on the storm key only: from 30 s before its hurricane until it passes, and in its squalls, a strike every 9–15 s is marked on the ground 1.5 s ahead at a player out in the storm, or at the casuarinas within 3 tiles of them; 20 health to whoever stands within a tile; crouched, diving, under a roof or in a pit, nothing. At sea since `el-rayo-en-el-palo`, 2026-12-22: in a crossing's squall a bolt burns a sail left set and takes 20 health at the mast; with the sail down they fall in the water) |

## Density check

With these additions: 39 creature types, 5 bosses, 11 weather events. Nothing picks a fixed number per island: every creature whose rule fits the chain, the hour and the island's number comes on a chance of its own, so two runs rarely repeat the same mix.
