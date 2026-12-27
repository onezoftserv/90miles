# 90 Millas — Items

Every item, with tags, effect and where it comes from. Items are `.tres` resources (`game/resources/items/<id>.tres`). Numbers are first-pass; tune in playtests. Study: Shattered Pixel Dungeon `items/` for the identify/upgrade pattern, DCSS item data for data-driven definitions.

Tags: `food`, `water`, `tool`, `weapon`, `material`, `wearable`, `shiny` (attracts barracuda), `keepsake`, `text`, `container`, `fuel`, `medicine`, `unknown` (needs identification), `secret` (never shown by charts, binoculars, map knowledge, route discovery, HUD markers or AI context, and never picked by item-tag spawns or found-text placement, so its spawn weight is 0; see "Secret items" below).

## Water (11)

| Item | Thirst | Source | Notes |
| --- | --- | --- | --- |
| Coco (green coconut) | +15, hunger +5 | Palms | Needs a knife (2 s) or a rock (`tuning-pass-1`: 6 s, thirst +10 only, no food); 1 use |
| Rain cup | +25 | Rain catcher: 1 per 30 s of rain (a squall's, the hurricane's), up to 3 waiting in it (`agua-dulce`: a whole squall fills it) | 1 use; stacks to 4 |
| Still cup | +40 | Solar still (destilador: plastic jug + nailon, on the ground): 1 per 150 s of sun from dawn to dusk, no rain, no shade, up to 2 waiting; or the pot distils one from seawater: a plastic jug in hand at the empty pot on a fire with more than 60 s of burn left, 10 s, the fire burns 60 s faster (`agua-dulce`) | Gets whoever is down back on their feet, a teammate or the player alone |
| Well cup | +30 | The lighthouse's well; the queue at the village's (`la-cola`) | Its card names no place and promises no lack of a line (`lo-que-dice-la-tarjeta`) |
| Pool water cup | +25; half the time the raw-water sickness (20 health over 30 s) | The resort's pool on the storm key (`el-hotel`): a 1 s hold, never runs dry | Raw: never revives. On a fire's sticks ("Hervir:", 20 s) it becomes a boiled water cup |
| Boiled water cup | +25 | Pool water boiled on a fire's sticks (`el-hotel`) | Gets whoever is down back on their feet, like a rain cup |
| Water pouch (`bolsa_de_agua`) | +35 | The patrol plane's box: 3, and 1 more for each extra player (`la-avioneta`) | Gets whoever is down back on their feet, like a rain cup |
| Seawater cup | +10, then −30 over 120 s | A plastic jug in hand, standing in the shallows or on a reef flat: a 2 s hold fills one, the jug stays in hand (`agua-de-mar`) | The desperate option |
| Rum (bottle) | +5, morale +15, energy −10, thirst −10 60 s later; two swigs in a row bring visions | Tourist wreck, the *Cero Impuestos* in the yacht graveyard, the dominoes' padlocked box, the consignas' cache | 3 uses; Papo's need; no `water` tag, never revives |
| Lata de cerveza (`cerveza`) | +5, thirst −5 60 s later; Ánimo +10 to every player within 3 tiles, the drinker included | Sealed in the floating cooler (set piece 1, `la-nevera-a-la-deriva`, 2026-12-16), and 2 in the galley of the *Dulce Vida*, in the yacht graveyard | 1 use (1.5 s), stack 4, weight 0.4; a warm can with no brand on it; no `water` tag, never revives, never laid as a pick-up or traded |
| Milordo | +20, hunger 0, morale +3 once a day | Craft: 1 sugar + 1 rain cup, 5 s, no station (the sugar's *Batir* use, `el-milordo`) | *Milordo*: sugar water served as "coffee". Not a meal (no energy), no `water` tag, never revives; seawater cups cannot make it |

## Food (17)

| Item | Hunger | Source | Risk |
| --- | --- | --- | --- |
| Crab (raw) | +20 | Beaches at night, tide pools | 30% poison |
| Crab (cooked) | +25, health +5 | Fire + raw crab | — |
| Fish (raw) | +30 | Spear, line | 30% poison; bait for turtle |
| Fish (cooked) | +35, health +10 | Fire | — |
| Lobster | +35 | Traps | Moray in some traps |
| Oysters (6) | +12, thirst +2 | Mangrove roots | Cuts hands without gloves on; red tide 60% poison |
| Conch | +25 | The *diente de perro* rocks at the water's edge, the tide cave's chamber | Its shell is left as the guamo, the conch horn (`conch_horn`; noise radius 15) |
| Bird eggs (5) | +10 | Mirta sells two (`todo-aparece`); the nests of the rocky key's bird colony (6, back every dawn) | Gulls |
| Sea grapes | +5 | Dunes | — |
| Mango | +20, thirst +10 | Fefa sells it (`todo-aparece`); the lighthouse's old garden (2, back every dawn) | Its card names no place (`lo-que-dice-la-tarjeta`) |
| Hutía (cooked) | +40, health +10 | Roast the raw one: caught by hand, or with the snare or the net, in the *monte* of the first two cays and the reefs | — |
| Iguana (raw) | +20 | The iguanas of the rocky key and the storm key (`la-iguana`): caught from behind at noon by hand, or at once with the net or the snare in hand | 30% poison, as raw hutía; roasts into the cooked one at a fire in 25 s (`cooks_into`, no recipe); the pot takes it as meat |
| Iguana (cooked) | +35, health +10 | Roast the raw iguana (rock, storm key) | — |
| Canned food (1990s) | +30 | Wreck galley | 20% poison; needs a knife or pliers to open, in the hand, over the pot and for a companion alike (`lo-que-dice-la-tarjeta`) |
| American ration (`racion_americana`) | +40 | The patrol plane's box: 2, and 1 more for each extra player (`la-avioneta`) | None; needs no knife |
| Toronja (grapefruit) | +5, thirst −2 | Fishermen's houses (1 in each of the village's 3, back every dawn; `el-caserio`); the lighthouse's old garden (1, back every dawn) | "Amarga." Cooks into the steak at a fire in 20 s (`cooks_into`, no recipe) |
| Bistec de toronja | +8, health +5, morale +5 to the eater once a day (`EffectData.limit` ONCE_PER_DAY, per player) | Fire + toronja | A joke dish, not a food source (cooked fish is +35). Grapefruit pith, breaded and fried (`docs/LORE.md` §3) |

Built by `content-batch-3` (owner, 2026-11-14), with first-pass numbers where the tables give none:

- The coco plum is *hicaco*, one of the plants below; it was listed twice.
- Raw crab and raw fish cook into their cooked forms in 20 s at a fire (`cooks_into`, no recipe). Cooked forms carry no risk but the red tide's, on fish.
- **Roasting** (`a-la-brasa`, 2026-12-12): every fire, a fogatica included, has sticks. At a lit fire, a press with raw fish, crab, hutía or turtle eggs in hand puts that stack on them, up to 3 of one kind ("Asar:"); they roast in their own `cook_time_s` (fish and crab 20 s, hutía 25 s, eggs 15 s) while the fire burns, and more put on starts the roast over. A press with an empty hand or other food that roasts takes them off ("Quitar del fuego:"); with wood or a tool in hand the fire's own prompts answer. A raw piece spoils on the sticks; a roasted one comes off with half the spoilage built up undone, a rotten one rotten. The pot and the sticks never share a fire, and a dying fogatica drops what was on its sticks.
- Every poison in these tables is the raw-food profile: 20 health over 30 s.
- "Oysters (6)" and "Bird eggs (5)" are stack sizes.
- Canned food opens with anything that opens cans (a knife or the pliers), one use per can, wherever it goes: in the mouth, in the pot or to a companion, who eats it too. Without one the prompt says "Te falta con qué abrir la lata." and nothing is taken (`lo-que-dice-la-tarjeta`).
- Oysters cut (bleeding) whoever picks them up without hand protection. In a red tide (`la-marea-roja`) they, the fish (raw or cooked), the lobster and the conch poison six times in ten. The Pescador eats raw fish safely, outside a red tide. The Ex-militar names wild tobacco on sight (`fruta-roja`).
- The game rolls these risks as the food is eaten or picked up: chances, statuses and pick-up effects all run (`item-effects-runtime`, finished by `efecto-entero`). Cooking at a fire runs since `a-la-brasa`.

### Food that keeps (`salpreso`, `la-nasa`, `enredado`; 2026-12-10)

- **Spoilage.** Food with a `spoil_s` turns while carried, per stack: fresh, *pasao* under 40 % of its time left (every gain halved), *podrío* at 0 (a quarter, and −12 health over 20 s). The item line says so, the card says what it gives in that state and how long it has left (`lo-que-dice-la-tarjeta`), and the slot shows it (a tint, and one or two wisps of smell). Raw fish, crab, hutía, iguana, lobster and conch keep 900 s (1.25 days; the two land meats since `cada-oficio-cumple`), oysters 720 s, raw turtle eggs 1200 s, cooked meat and fish, cooked turtle eggs and birds' eggs 1800 s, mango and sea grapes 2400 s. Coconuts, cans, the identify-game plants and salted catch never spoil. Food the island lays has no clock until it is picked up; what a player sets down goes on spoiling where it lies (`suelta-algo`).
- **Sal de charco** (`salt`): 2 crusts of 2 on each island's rocks (or tide line), a 3 s hold. Its use salts one carried raw fish, lobster or crab into pescao salao in 4 s, anywhere.
- **Amarre marinero** (`raft_amarre`, `el-manual`): a mend no one starts with: 1 rope alone at the raft, 10 s, +45 integrity. Learned for the run by putting together *el manual mojao* (three loose pages and a stand, on one island of islands 2 to 5), or lent for 2 mends by Tito ("Te tiro un cabo", for a trade value of 4, more while he is wary (a chavito is worth 5), once a run).
- **Tendedero** (drying rack): 2 driftwood on the ground with the raw catch in hand, 6 s, no bench. Holds 4; dries fish in 180 s and lobster or crab in 240 s of day sun, never at night or in any rain, into pescao salao. What hangs still spoils until it is dry; what rots there says so and comes down as it is, and a rotten catch is never hung (`lo-armado-cumple`).
- **Nasa** (trap): 2 driftwood + 1 rope on the ground with the rope in hand, 8 s. Bait it with the food in hand; the bait lies in it as food on the ground, so the night's crabs can rob it unless the light of a fire or a lamp covers it, and at dawn, by day and at dusk a gull can, whatever burns beside it. At dawn: raw fish → 1 lobster (80 %), raw crab → 1–2 fish (75 %), sea grapes → 1–2 crabs (90 %), mango → 2 crabs (90 %), lobster → 1–2 lobsters (60 %), any other food → 1 crab (60 %); podrío bait +1.
- **Atarraya enredá** (`net_tangled`): what the net is after a throw, until 8 s of untangling.

All numbers live in `game/resources/food_tuning.tres` and the item files.

### Making things (`caldero`, `jaba-amarra`, `relleno-de-goma`; 2026-12-10)

- **Caldero de lata** (`caldero`): what an eaten *lata de carne rusa* leaves. In hand, a press sets it on any lit fire or fogatica (the one spent on the raft's fogón stands on it already); then each press with something to eat in hand puts one unit in (2 to 3), and a 4 s hold with an empty hand cooks. No bench. The dish is read from the ingredients' cook tags in `game/resources/caldero.tres`, one serving per piece of substance, never with a poison roll:
  - seasoning (sea grapes, a swig of rum) + catch or meat → **sancocho sazonao**: Hambre +38, Salud +15, Ánimo +12;
  - salt + catch or meat → **sancocho salao**: Hambre +34, Salud +15, Sed −4, keeps 5400 s;
  - fruit alone (mango, coconut) → **compota**: Hambre +22, Sed +10, Calor −15;
  - catch or meat → **sancocho**: Hambre +38, Salud +15, keeps 1800 s;
  - anything else, or a *podrío* piece in the pot → one **mazacote**: Hambre +12, Ánimo −3.
  Plants of the identify game never go in the pot. A lit fire adds 1 Calor per second within 2 tiles between 10:00 and 16:00.
- **Jaba amarrá** (`jaba_amarrada`): with a cloth in hand and a rope, 3 s on the ground spread a *jaba abierta*; a press puts the stack in hand on it (up to 4 stacks; no keepsakes or secret items), a 2 s hold ties it into one slot. Sealed: no gull, crab or thief takes food from it, nothing counts what is inside, it weighs what it holds, and a fall overboard, the king tide and the hurricane's surge never take it. Food inside spoils at the same pace as loose food. "Abrir" (1.5 s) brings out what fits and leaves the cloth; the rope is spent. Numbers in `game/resources/jaba_tuning.tres`. What lies on the spread jaba, before it is tied, spoils at the loose pace (`la-nevera`, 2026-12-16; it never spoiled before).
- **Nevera** (`nevera`, `la-nevera`, 2026-12-16): the tourists' empty cooler (weight 2; it floats, open sea, king tide and surge alike), found once by the sunk tour boat on a maze mangrove key. In hand, "Abrir Nevera" (1 s) sets it down open where the player stands; a press puts the stack in hand in it (up to 4 stacks; no keepsakes or secret items), and a 1 s hold with nothing in hand closes it into one slot, the **nevera cerrada** (`nevera_cerrada`). Sealed like the jaba, and food inside spoils at half the pace of loose food, in the bag and in the cajón. "Abrir" (1 s) brings out what fits and leaves the empty cooler; empty and open, "Recoger Nevera" (0.5 s) picks it up. Open, it keeps nothing cool: what lies in it spoils at the loose pace. A raft lost to the landing brings it ashore opened, beside what it held. Numbers in `game/resources/nevera_tuning.tres`.
- **Cámara (inner tube), the spare one**: lashed to the raft as the **relleno de goma** (`raft_relleno`: 1 tube + 1 rope, 12 s, +15 to the raft's maximum) or as the defensas; or slung on the body (the tube in hand): a rider who falls in keeps it, pays half the energy in the water, drowns half as fast and climbs back in half the hold, but swims at ×0.75. One tube, one use. Numbers in `game/resources/floats.tres`.

## Plants (10) — the identify game

Nine are unknown; sábila is always known (it ships as `aloe`, and the Médico starts with it; owner, 2026-11-14). Plants of one look group (fruit, mushroom, herb) share tags, stack size and weight, so nothing on the item gives it away. Each run draws a look for each plant below from its seed (`identify_tuning.tres`: 8 fruit looks, 3 mushrooms, 4 herbs, so a group always has looks to spare; "fruta roja", "baya morada", "hongo blanco"…); the manchineel is always "fruta verde", the small green apple, and no other plant takes it; no two plants of a group look alike. Until the party knows it a plant shows only its look: its name and icon on the ground, in the bag and in the prompt, a card whose uses read "Comer: ¿?" with "Ni idea de qué es: comida o veneno" and nothing else, and an item line that asks ("¿Qué hará? Pa' saberlo hay que probar."). Its use is never refused as "nothing to do", because eating it is the test. What names it for the whole party, said once on every screen ("Fruta roja: ¡era noni!"): its first finished use; a touch that lands (the guao on a bare hand); a Médico seeing it (in their own bag, on the ground within 3 tiles, in a teammate's bag within 2); the ex-militar seeing the tobacco; anyone standing by Doctor Alfredo; a trader selling it; a text or a talk with `IDENTIFY_ITEM`. Every player's profile keeps every plant the party named, however the run ends, and brings them to the next run unsaid (GAME_DESIGN §14 "All of them, forever"). Every journey island grows 3 or 4 of them on its dune and scrub (`fruta-roja`, 2026-12-13).

| Plant | True effect | Lore |
| --- | --- | --- |
| Manzanillo (manchineel) | −50 health over 60 s, thirst ×2 for the same 60 s; it is poison, so the HUD says *Envenenao* while it runs and a noni ends both (`lo-que-dice-la-tarjeta`) | The little apple of death |
| Guao | Touch with no gloves on: burning 20 s, no food | Cuba's poison ivy, worse |
| Jagüey fig | +15 hunger | Safe, sticky |
| Uva caleta (sea grape, unripe) | +3 hunger, thirst −5 | Sour and useless |
| Hicaco (coco plum) | +8, thirst +3 | Safe; the dunes' coco plum |
| Guanábana (rare) | +25, thirst +15, morale +10 | Grandmother's fruit |
| Noni | +5 hunger, heals 10, cures poison: bad food's, the manchineel's, the lionfish's | Smells like vomit, works |
| Sábila (aloe) | Stops bleeding, cures sunburn and a jellyfish's sting (`detalles-de-la-fauna`), and heals 5 at once, on you or a bleeding teammate within 1 tile; refused at full health with nothing to cure. | Known to any Cuban over 40, so always identified (`aloe`) |
| Hongo de playa | 40% visions for 2 min, 60% +10 hunger; the row says both as a chance | A coin flip. Ramón sells it on the first reef; with a raw fish in the bag its first use rubs it in (6 s) and makes the *carnada dormilona* anywhere, no bench (`todo-aparece`); the only way to make it since `cada-cosa-sirve` |
| Hierba de tabaco silvestre | Morale +10 when smoked (needs fire) | Ex-militar identifies on sight |

## Tools (21)

| Item | Use | Durability | Source |
| --- | --- | --- | --- |
| Cuchillo (knife) | Open coconuts, cut nets, craft; weapon 10 dmg | 40 uses | Hut, grandfather keepsake |
| Machete | Weapon 20 dmg, cut mangrove paths (in hand, it cuts the roots it wades: a trail walked at 0.8 instead of half, a use every 10 new cells, `la-trocha-y-el-alicate`), open coconuts | 60 | The tide cave's chamber on the reefs (`todo-aparece`); the Ex-militar starts with one |
| Botella rota (broken bottle) | Weapon 8 dmg; a cut that does not kill bleeds the creature 1 health a second for 10 s, under a net and asleep too, and that death is a kill (`la-herida`); shiny | 5 | Buried caches from the sandbar on (`todo-aparece`); wrecks once built; the desperate weapon |
| Spear | Fish in shallows (`la-pesquera`: a 3 s strike in shallows, brackish water or on a reef flat, 2 energy and a use, a raw fish on 35%); weapon 12 dmg; shark nose hit | 30 | Craft at the bench: driftwood + a blade, 15 s (`todo-aparece`) |
| Fishing line + hook | Fish from shore or raft (`la-pesquera`: from any cell with deep water within 2 tiles, an 8 s wait, a raw fish on half of them for a use; no bite costs nothing. At sea, the stern line of `pesca-de-arrastre`) | 25 | Pescador start, Ramón, the stranded boat of the first two cays |
| Lure (shiny) | Fish ×2 rate (carried: the shore line waits half as long, the stern line gets more bites); attracts barracuda when swimming | — | Mirta sells one; the tide cave's chamber on the reefs |
| Net | In hand: cast in the shallows (5 s, 0–3 fish), or thrown over night crabs it tangles them 8 s, tears 3 uses and must be untangled (`enredado`); set on the sand (1.5 s) it is a trap overnight like the snare (`el-lazo`) | 15 | Washed up on about 1 island in 3; captain's chest |
| Snare | Pressed on a cornered hutía, catches it. Set on beach, dune or scrub (1.5 s hold; it lies as a pick-up with its uses): a crab of either kind (the red ones since `lo-armado-cumple`) that came within 8 tiles during 60 s of night or more is a raw crab beside it, and a hutía a raw hutía (`la-jutia`), at dawn on half the dawns (× the setter's Pesca luck), 1 s to take out, Pesca practice; 1 use a catch (`el-lazo`) | 10 | Craft at the bench: driftwood + rope, 10 s (`todo-aparece`) |
| Pliers | Pull nails (in hand at the freighter's plates: 2 nails a 4 s pull, four pulls, a use each, `la-trocha-y-el-alicate`), open cans, repair (in hand: every repair hold and every mend of the raft halved, no wear, `cada-oficio-cumple`); building ×1.5 | 50 | Buried caches, rare (`todo-aparece`); beside the almendrón; the Mecánico starts with one |
| Binoculars | Start the swim to the next cay under a clear sky (in the calm's glare, 10:00 to 16:00, only with the sunglasses worn); they reveal no other route | — | Rock cairn, captain's chest (built, `el-cofre-del-capitan`) |
| Compass | With the charts, in one bag, holds the course against the current; alone it holds nothing. The Gulf Stream route | — | The tide cave's chamber on the reefs; laid on the cay that offers the Gulf Stream (the lighthouse's, a reef or the last sandbar) |
| Charts | Gulf Stream route; with the compass, holds the course; island layouts for the chain (carried, they chart the whole island the party stands on in the run menu's map, never a secret one) | — | Caridad (quest) |
| Mirror | Signal the fishing boat at noon under a clear sky, as a fire does at night (`que-te-vean`); shiny | — | Observation post |
| Lighter | Instant fire; 20 uses. In hand it is the one that lights; in the bag, the quickest of what lights a fire is (`cada-oficio-cumple`) | 20 | Rope cache |
| Flint + steel | Fire in 10 s | — | The boost *Chispa*, bought with puntos between runs, puts one in the bag at the start; no recipe makes it |
| Shovel (oar) | Dig shade pits, bury stashes (`la-pala`); buried caches come up faster; dig in for the hurricane (while it is warned or blowing, bare hands dig a pit too, in 12 s) | 30 | Craft at the bench: 2 driftwood + rope, 25 s; the Ex-militar knows how, and the reservist's manual teaches it |
| Tabla (surfboard) | Base for the sail; no use alone | — | The rental shack (1–2), tourist wreck (30%), the *Miss Hialeah* in the yacht graveyard (`los-yates`). "Era de alquiler. El recibo dice 'devolver antes de las 5'. No dice de qué día." |
| Tabla con vela | Activate with trade wind to cross on the board route; one per rider; used up | — | Craft at a workbench: board + tarp + hardwood + 2 rope, 60 s (Mecánico ×2) |
| Guamo (conch horn) | Blow it ("Tocar"): noise radius 15, heard by every player near; never used up. In hand when hailing the fishing boat, it stops for sure (`que-te-vean`) | — | The conch's shell, left in the eater's inventory with the last bite (`content-batch-4`), one a player (`cada-cosa-sirve`) |
| Chismosa (blackout lamp) | In hand or set down ("Poner") at night: light for 3.5 tiles, crabs of either kind keep 3 tiles off (the beach's since `lo-armado-cumple`; the ship's rats don't mind it), a patrol in sight makes you out from 11 tiles without its beam. Burnt dry it is a *chismosa seca* (`la-chismosa`) | 6 units of 45 s | A buried cache (dry), the empty raft on the reef (dry), the crossing's flotsam (dry, `lo-que-flota`); craft dry at a workbench: broken bottle + rag, 15 s; filled from the bidón |
| Mechón (torch) | The same, brighter and shorter: 4.5 tiles, crabs at 3.5, seen from 16; a squall burns it three times as fast | 4 units of 30 s | Craft at a workbench: driftwood + rag + dry grass, 10 s; or soaked from the bidón anywhere: driftwood + rag |

## Materials (19)

| Item | Used in | Source |
| --- | --- | --- |
| Driftwood | Raft, fire, spear, shelter | Beaches; storms pile it on shingle |
| Hardwood | The surfboard's mast (1), the oars of the lighthouse's rowboat (2); split at a bench into 2 driftwood | Floats by on crossings (`todo-aparece`); the mangrove's hardwood hammock and the storm key's casuarinas (2 each) |
| Inner tube | Raft flotation (2 per raft); the raft's defensas (1, with a rope) | Flotsam, other balseros |
| Plastic jug | The solar still (with a nailon; comes back when an empty still is taken down), distilling seawater at the pot, filling a cup of seawater in the shallows | Flotsam |
| Nailon (plastic sheet) | The solar still (with a plastic jug); tears when the still is taken down | One near the landing of every island from the third on, whatever its kind, one more per extra player (`agua-dulce`) |
| Rope | Raft, snare, tie-down | Wrecks, traps, cache, Ramón |
| Fishing line (spool) | A hand line: with a stick from the shore it rigs a fishing line (Armar, 5 s, `equipment`) | Mirta sells two on island 4 |
| Tarp | Sail, shade, rain catcher; the raft's toldo (1, with 2 driftwood) | Hut, tourist wreck |
| Nails | Repair the stranded launch (4), the mangrove's skiff (6) or the almendrón (6); reinforce the raft, the clavazón (4: +20 to its maximum) | Observation post, galley |
| Resin | Seal the stranded launch or the skiff (2) | Laid on the cay that offers either repair; the *Segunda Hipoteca* in the yacht graveyard |
| Dry grass / needles | Fire starting | Dunes, casuarinas |
| Plumas de gaviota (gull feathers) | Fire starting: one is the tinder of a fogata, a fogatica or the raft's stove, never fuel; stacks to 10, weight 0.1. "Prenden como yesca, pero la peste a pluma quemá no te la quita nadie." (`las-plumas`, 2026-12-15) | The rocky key's bird colony: 4 among the nests, back each dawn; none on the quarry |
| Cloth (shirt, towel) | Gloves, rope (2 braided), a torch, a chismosa's wick, a tied bundle; bicycle tubes, the raft's caulking and dew water | Wrecks, buried caches, Tito |
| Tire | Sandals: cut with a blade and a rope, 12 s, anywhere (`cada-cosa-sirve`) or at a bench | Ramón sells one |
| Tanque abollao (dented drum, `tanque_55`; the 55-gallon one is the heavy find `wreck_drum`) | Float for the almendrón (4); weight 2, stacks to 4; floats only, never fuel | Fishermen's houses (2), resort generator (2–4), the car (2) |
| Propela | Welded to the car's drive shaft (1) | The car |
| Bidón de combustible (fuel jug) | Tags `fuel`, `container`; spent by each almendrón crossing, Caridad's lamp (2) and wreck repair; weight 4. Built by `la-chismosa` as `bidon`: 4 uses, each fills a dry chismosa or soaks a torch (driftwood + rag), with no bench. Since `el-apagon` (2026-12-15) poured whole into the resort's generator: 75 s of running a use left, the hotel lit at night while it runs | Village dock (1), resort generator (1–2); today a buried cache, a quarter of reef flotsam lines and the crossing's flotsam (`lo-que-flota`) |
| Azúcar (sugar) | Milordo; ingredient only, its one use (*Batir*) stirs a rain cup into a milordo, stacks to 5 | Freighter galley (1–2), balseros' camps (trade, not built) |
| Cámara de bicicleta (Chinese-bicycle tube) | 2 + 1 cloth (resin until `cada-cosa-sirve`) → 1 inner tube at a workbench, 30 s; weight 1, stacks to 4 | Fishermen's houses (1 each in houses 1 and 2; `el-caserio`, recipe `camaras_de_bici`); the flotsam line (30%, 1–2, respawns after a squall; `toronjas-y-camaras`). "Esta cámara cruzó La Habana mil veces. Ahora le toca cruzar el mar." |

## Wearables (9)

| Item | Effect | Trade-off |
| --- | --- | --- |
| Sombrero de yarey (straw hat) | Heat −30% | Blows off in squalls |
| Life vest | Float at 0 energy; +buoyancy | Swim speed −20% |
| Wetsuit scrap (top) | Swim thirst ×2 instead of ×3 and the cuts of the shallows' urchins and stingray −50% (`la-cuera`) | Heat +20% on land |
| Fins | Swim speed +30% | Walk speed −30%; must remove |
| Sandals (tire + rope) | Immune to urchins, stingray, ants | — |
| Gloves (cloth) | Worn: oysters without bleeding, guao without the burn | — |
| Sunglasses (shiny) | Binoculars work in scorching calm glare | Barracuda |
| Military belt | +2 inventory slots | Ex-militar start |
| Sombrero de yarey con cinta roja (`sombrero_cinta_roja`, secret) | Heat −30%, like the yarey hat | Never blows off (it has a chin cord). Worn once, everyone in the party keeps it for *Tu pinta* (`pelos-ganados`). Only one, hanging on the lean-to of the secret cay |

Built by `content-batch-4` (owner, 2026-11-14): every tool, material and wearable above that had not shipped, except the seven of `content-batch-11` (both boards, the drum, the propeller, the fuel jug, sugar and the bicycle tube; all have shipped since, the fuel jug as `bidon` with `la-chismosa`, sugar with `el-milordo`). Numbers the tables do not give are first-pass (weights, stacks, the broken bottle's 10 s of bleeding):

- Tools whose durability is "—" (lure, compass, charts, flint and steel, the horn) and every wearable never wear out.
- Every capability is the "Use" column's, no more: the machete opens coconuts and cuts paths, the shovel-oar digs and buries, the net fishes and traps, the charts navigate the stream and reveal layouts (the run menu's map, `el-mapa`), the compass and the charts together hold the course. Only the broken bottle, the lure, the sunglasses, the mirror, the GPS and the chavitos are shiny.
- Worn slots: hat on the head, sunglasses on the face, wetsuit on the body, life vest as a vest, gloves on the hands, belt at the waist. Fins and sandals share the feet: a player picks swim speed or safe feet.
- The lure's ×2 is the line-fishing rate and the pliers' ×1.5 the build speed, both while carried; the wetsuit's "×2 instead of ×3" sets the swim thirst factor to 2. Life-vest "+buoyancy" is its float at 0 energy.
- The sandals' immunity lives on the urchin, stingray and fire-ant files (their worn-item counters), not on the sandals. Overnight the net catches crabs of either kind and the snare those and hutías (`trap_catches`; `el-lazo`, `la-jutia`, `lo-armado-cumple`); a hutía (the monte paraje's) is also caught by pressing the snare or the net on it when it is cornered.
- What runs today: the pliers open cans, pry the freighter's nails and halve repair holds and the raft's mends, the machete opens coconuts and cuts a trail through the mangrove, flint and steel are the fire's fast tool, and the conch leaves its horn. Weapons (`la-pelea`), fishing from the shore with spear, line and net (`la-pesquera`), traps left overnight (`el-lazo`), holding the course with compass and charts, and the horn's noise all run too.
- The pit (`la-pala`, 2026-12-12): with the shovel-oar in hand, "Cavar Hueco" digs a pit where the player stands (a ground recipe: beach, dune, scrub, hammock or casuarina; 8 s, 5 energy, one shovel use). Its cell is shade from the sun on every peer (heat falls, no sun thirst, a siesta may be taken, a player in it is hidden in any posture), but no roof: the rain still soaks and a fire's smoke still shows. A press with a stack in hand buries it whole ("Enterrar:"), up to 4 stacks, a sealed bundle whole, never a keepsake or the secret's items; a press with nothing in hand digs out what fits ("Sacar del hueco:"). Buried food keeps turning; nothing steals from a pit; the king tide takes what is in one it floods, but for a tied bundle or a cooler; what is buried stays when the party sails.
- Wearing (`equipment`, 2026-12-12): a wearable's one use, Ponerse, puts it on (donning: hat and sunglasses 0.5 s; gloves, belt and sandals 1 s; fins 1.5 s; life vest 2 s; wetsuit 3 s) and Quitarse takes it off; it stays in its strip slot with a green mark, one per place, and a stack that leaves its slot comes off. A wearable works only worn; the pliers, the lure and the keepsakes work carried; each item counts once, and modifiers multiply (a Mecánico with pliers builds three times as fast). Running: the hats' heat ×0.7 (at sea too), the fins' swim ×1.3 and walk ×0.7, the vest's float at 0 energy at sea and swim ×0.8, the wetsuit's swim thirst 2 and heat ×1.2 on land, the pliers' build ×1.5, the lure doubling the stern line's bites. A squall takes a worn yarey hat into the sea (one in the bag stays), and the player warns when the squall is called. Sources: Ramón sells the yarey hat, Mirta the wetsuit, Tito the life vest; the fins are in the tide cave. Gloves and sunglasses (`las-prendas`, 2026-12-13): the gloves are cut from one rag with a blade at the bench and, worn, stop the oyster cut; worn sunglasses let the binoculars see through the scorching calm's midday glare (10:00 to 16:00), which otherwise hides the next cay, and Fefa sells one pair. Sandals (`los-erizos`, 2026-12-13): made at the bench from a tire (Ramón sells one) and a rope; worn, the urchin field in the reef shallows cannot prick them (its counter). The belt (`el-cinto`, 2026-12-13): worn, two more slots on the strip; it comes off only when its pockets' contents fit in the bag, and the Ex-militar starts with it on. The sandals stop the stingray and the fire ants too, and the wetsuit halves a cut taken in the water (`la-cuera`).

## Wreck loot and oddities (16)

| Item | Effect | Lore |
| --- | --- | --- |
| Flare (×2) | It calls no boat (at night the fishing boat looks for a lit fire). Built by `bengala` as a thrown decoy ("Tirar", one use): it lands 7 tiles the way you face and burns 40 s; a patrol boat in sight within 18 tiles goes to look at it and spots nobody while it burns; with no dry ground that way it is not thrown and stays in the bag, and a boat already chasing a swimmer ignores it (`lo-armado-cumple`). Today from a buried cache, the mangrove's tour boat (1), a quarter of reef flotsam lines and the crossing's flotsam (`lo-que-flota`) | Pick who sees it |
| Radio (dead) | Nothing until a battery; then the radio fragments. Built by `la-onda-corta` (2026-12-15) as El Loco's radio in the rocky key's cave mouth, a fitting and not an item: a truck battery within a tile and a half powers it, and a 3 s hold (*Sintonizar el radio*) catches the next broadcast, an hour of clock (30 s) apart | |
| Car battery | Powers the radio or charges Yunior's phone. Built as the truck battery (`wreck_battery`, a heavy find, `lo-pesao`): rolled on reefs, and since `la-onda-corta` (2026-12-15) one lies in El Loco's cave on every rocky key, 2 tiles from his radio; dragged beside it, set down or carried, it powers the radio. Yunior's phone charges by the solar charger instead | Heavy: never in the bag, dragged by one or carried by two |
| Solar charger | Built as `cargador_solar`: Yunior's errand (`los-encargos`), and since `el-cofre-del-capitan` (2026-12-22) CHARGE ("Cargar") 10 s, by day under a clear sky: +6 morale to every player within 5 tiles, once a day, never spent, no noise | Captain's chest; beside a flotsam line while Yunior is along |
| VHF handset | Call the Miami fisherman once, far chains only. Built by `el-canal-68` (2026-12-15) as `vhf`: CALL ("Llamar") 3 s, held only on a far or final island (the condition `DISTANCE_BAND_IS` far or final: the storm key, the shipwreck, the last bar, the buoy); its one charge spent, it sets the run flag `pescador_radio` and every player reads his answer ("Aquí el 68, te copio. Antes del arrecife salgo a buscarte."), and he comes on the Strait in the last patrol's place. Nearer in the call is refused with "Pura estática. Desde aquí no se oye a nadie." and the handset kept. Weight 1 | Contraband in Cuba, wrapped in nylon, a «68» taped on its back. Built: one under the roof of the fishing village's middle house (the village comes on about one coast cay in three) |
| GPS (dead battery) | Beside a truck battery (2 tiles, 4 s): one reading, and the next crossing with a current is held on course while anyone is aboard. Built by `las-rarezas` (2026-12-22) as `gps`; half of El Loco's caves have one, on the rock within 4 tiles; the battery lies 2 tiles from his radio | Overshoot insurance |
| Expired medicine | Swallowed: 50% heals 30, 10% poison, the rest nothing (`cada-cosa-sirve`) | A Médico reads the label and never takes a bad one; Doctor Alfredo's dose |
| Cigars (box) | Morale +15 per cigar, 3 to 5; needs fire; each sends up a puff the patrol boat sees as it sees a fire's smoke. Built by `las-rarezas` as `habanos` (*Tabacos de caja*): the freighter (50%), the tour boat (25%) | A famous brand's band, obviously fake; the brand is never named |
| A Bible / a Granma newspaper | Pages are fire starter (10 fires); reading = morale +5. Built by `las-rarezas` as the newspaper `periodico` (*Periódico viejo*): ten sheets of tinder, or a text of four official pages; the freighter (60%), the keeper's house (50%). The Bible is not built: one paper does both jobs | Players choose which they burn first |
| Baseball | Thrown weapon 8 dmg, returns if you fetch it; morale +5 to play catch. Built by `la-pelota` (2026-12-22) as `pelota` (*Pelota vieja*): the attack button throws it up to 6 tiles; what it hits takes the usual hit (three times as much if it had not seen you), and the ball lies there until somebody fetches it, never in deep water. With nothing in reach it stays in the hand. "Tirar" (3 s) tosses it up: Ánimo +5 to everyone within 5 tiles, once a day, alone too. By the reef's empty raft (40%) and the blue raft beside the freighter (60%) | Every raft had one |
| Dominoes (set) | At a fire at night with another player or a companion: a night of play, Ánimo to its ceiling at dawn for everyone at the table, no night's sleep. Built by `el-domino` (2026-12-16) as `dominoes`: DEAL ("Jugar") 2 s, at night within 2 tiles of a lit fire, never spent, weight 1, never rolled as loot. The host seats the players within 3 tiles who are awake, still, on land and not out of thirst (four at most), or with none a companion; a game of at least half the night sets Ánimo to its ceiling and gives no night's energy, and the crabs eat the food left out within 12 tiles. Laid once a run by set piece 12 (ISLANDS) at camp | Nobody leaves mid-game: whatever gets one up ends it for the whole table |
| Hand pump + bilge bucket | Carried by someone aboard: leaks drain any vessel half as fast, and a squall takes 30% less. Built by `las-rarezas` as `bomba_achique`; a third of the freighters and of the mangrove's stranded skiffs have one | |
| Botija | Blow into the emptied fuel jug at a lit fire (20 s): a bass note, morale +5 to players within 5 tiles once a day, +5 more with a Músico or the cassette present; plays no real song. Built by `la-botija` (2026-12-15) as `botija`: PLAY ("Tocar") 20 s within 2 tiles of a lit fire, never spent, weight 1; +5 morale to every living player within 5 tiles of the player, once a day each, and +5 more to each of them when a Músico is among them; the note is an 8-tile noise (source `botija`) and every peer within hearing plays `botija_note`, placed. The cassette (`casete_son`, 2026-12-22) brings the same +5 | Given to whoever starts the almendrón; also loot in the fishermen's houses (30%) and resort generator (50%). "En Cuba nada se bota: se reasigna." Built: the starter of the almendrón gets one (none with a full bag), the village's third house always holds one (the village comes on about one coast cay in three), the resort's generator shed half the time |
| Brújula rota (`brujula_rota`, secret) | Points to secrets: a HUD needle, shown only to its carrier, aims at the nearest concealed item on the island or at the secret cay's unopened chest and steadies as you close in. Never steers and never cancels drift | Concealed (reveal radius 3 tiles, 1.5 s hold to dig it out) on a mid-run island in 1 run in 3. "La única brújula que nunca te manda pa'l Norte." |
| Mapa sin norte (`mapa_sin_norte`, secret) | Does nothing alone; its text names the kind of spot where this run's compass hides. Never counts as charts | Concealed like the compass, on a different mid-run island. "Una X, {pista} y una rosa de los vientos torcida. Se nota que lo dibujaron con una brújula que no sirve." (`{pista}` is the hint phrase, see "Secret items") |
| Bale (`fardo`) | Nothing: heavy (5 of the bag's 30), never opened, never sold. Its owners come for it, and on their deal it buys their tow. Built by `el-fardo` (2026-12-16), set piece 10 (`ISLANDS.md`): it floats down a lane on one crossing in twenty, once a run, and a rider aboard hauls it in with the grab hold (a swimmer's touch does not take it; no free slot or over the weight limit, it keeps floating). Taken, it sets the run flag `set_piece:the_bale:agarrado`, and its owners (`BESTIARY.md` #35, the bale's owners) stand on the beach of every island after, by night, until they meet the party: their deal takes the bale and nothing else for the tow, their robbery takes it with everything but keepsakes. Stack 1, no use, never rolled as loot, laid by no chain, POI or layout | «Lo que tenga adentro, mejor ni preguntarlo: eso tiene dueño, y el dueño lo anda buscando.» What is inside is never named |

## Keepsakes (9)

See `GAME_DESIGN.md` §14 for unlocks. Each is one inventory slot and cannot be lost: a player who dies and comes back with the party still has it.

| Keepsake | Effect |
| --- | --- |
| Foto de la familia | Morale drain −30% |
| Cuchillo del abuelo | Start with a knife (unbreakable) |
| Medalla de la Caridad | One free revive per run |
| Nudo del pescador | The raft its holder rides takes 15% less from rocks and debris |
| Pedazo de mapa | Once a run, reveals one hidden route, 15 s after landing on the first island that hides one (`pedazo_mapa`) |
| Casete de son | The Músico's first song without a Músico, once a day, on its own little player (`casete_son`); also brings the botija's +5 |
| Pelota firmada | Morale +10 to everyone within 8 tiles when thrown, once a day, never spent; unlocks if Yusnavy reaches land (`pelota_firmada`) |
| Llave del almendrón | Building ×1.2 for the holder; unlocks by landing once. "La llave de un carro que está en el fondo del mar. O en Hialeah. Depende de cómo te fue." |
| Pluma de galleguito | Island gulls and the final galleguito never take what the holder carries (food on the ground is anybody's); unlocks by being caught by the coast guard once. "Una pluma gris. Él llegó; tú no. Por lo menos los galleguitos ya te conocen." |

## Found texts (17 types)

Readable items. Important ones (marked AI) are generated per run in v3; until then every text is handwritten (HW).

| Text | Where | AI |
| --- | --- | --- |
| La libreta de Ramón | Beside him on island 3. Built by `los-papeles-que-faltan` (2026-12-22): `libreta_ramon`, four rafts he sold rope to, the next one a read | AI (v3); HW now |
| El diario del Período Especial | Camp ruins. Built by `el-diario-y-el-sobre` (2026-12-15): `diario_periodo_especial`, beside the mangrove's old camp on its hardwood hammock, once a run; four handwritten days, one a read, in order | AI (v3); HW now |
| Las cartas de la Yuma | El ahogado, on the shore by the wreck. Built by `el-ahogado` (2026-12-22): `cartas_de_la_yuma`, given by either choice at the drowned man, once a run; five handwritten pages read in order | AI (v3); HW now |
| La lista | Lighthouse wall. Built by `los-papeles-que-faltan` (2026-12-22): `la_lista`, a copy of the names, by the tower, read whole | AI (v3); HW now |
| Bottle note | Any beach. Built by `las-botellas` (2026-12-16): `bottle_note`, *Una botella con papeles*, beside the flotsam line of the first generated island, once a run; four handwritten papers in four hands, the next one a read, from run to run too (ninety miles, the cousin carried to Carolina, the packing list, the curse at the current) | AI (v3); HW now |
| Reply bottle (to your own note) | Later island | AI |
| Wall slogan | Bunkers, wrecks. Built as island signs (the coast cay's post, the fishing village) and the consignas walls; none quotes a real person (`las-botellas`, 2026-12-16, swapped the post's one that did for the gusano slogan and its reply) | HW |
| Radio fragment | Radio + battery. Built by `la-onda-corta` (2026-12-15): four broadcasts on the cave's radio data (`pois/cueva_de_la_radio.tres`), heard and never carried: each listener within 8 tiles reads it on the note label, 10 Ánimo the first hearing of a stay | HW |
| Tourist menu board | Tourist wreck. Built by `los-papeles-que-faltan` (2026-12-22): `menu_lancha`, not at the river mouth | HW |
| Patrol logbook page | Patrol dinghy. Built by `la-chalupa` (2026-12-16): `bitacora_guardia`, *Hoja de la bitácora de la guardia*, given to the player who steals the guard's dinghy (nothing when it does not fit their bag); four watches of the patrol boat's log in formal Spanish, the next unread one a read | HW |
| Yunior's school notebook | Yunior. Built by `los-papeles-que-faltan` (2026-12-22): `cuaderno_yunior`, his thanks for the solar charger; four pages of homework | HW |
| Captain's log (the freighter) | By the freighter's hull. Built by `las-rarezas` (2026-12-22) as `diario_capitan`, four entries, one a read | HW |
| Se vende (note) | The raft-for-sale POI on sandbar and coast cays | HW |
| El fallo del pilote (the board) | The piling off the final sandbar | HW |
| La lista de Caridad | The dark lighthouse, by the keeper's house (`lista_de_caridad`, `la-luz-de-caridad`, 2026-12-21). Four pages read in order; the last says what the tower's lamp takes | HW |
| El sobre de tres generaciones | Keeper's house, camp ruin (40% each). Built by `el-diario-y-el-sobre` (2026-12-15): `sobre_tres_generaciones`, rolled once per island beside the lighthouse keeper's house and the mangrove's old camp, lying at the first that comes up, once a run; five pages read whole, in order | HW |
| Llegaste tarde (`nota_llegaste_tarde`, secret) | The chest on the secret cay | HW |

The lore additions also give four existing texts new handwritten entries, no new files: bottle note (four entries that become its offline fallbacks), wall slogan (four slogans, each with a reply written under it), radio fragment (three broadcasts from generic stations) and the Special Period diary (four fallback pages). Every text is original, uses real places and years but only invented people with first names, and keeps its sources in `docs/LORE.md`. Each gives +10 morale on first read, as every found text does. Since `el-diario-y-el-sobre` (2026-12-15) a found text is read from the inventory (its Leer use): it spends nothing and can be read again; its pages open one at a time on the reader's own sign-note card, by the text's pick mode (one at random, the next unread, or all in order), and the +10 Ánimo comes the first time each player reads it in a run.

## Secret items (change `secret-cay`)

Four items tagged `secret`, for the hidden cay (`ISLANDS.md`, "El cayo sin norte"). In 1 run in 3 the compass and the map hide on two different islands from 2 to 5; with both, the party can detour to the cay. Every number lives in `game/resources/secret_tuning.tres`; the reveal radius is the items' own `conceal_radius_tiles`, and the tuning names which two items are the pieces (`map_item_id`, `compass_item_id`). Nothing secret is ever shown by charts, binoculars, the lighthouse, keepsakes, NPC reveals, route discovery, carried map knowledge, HUD markers or the AI. All four have `spawn_weight` 0, so no item-tag spawn or found-text placement ever picks them; the content validator rejects a `secret` item with a spawn weight above 0.

- **Brújula rota** / *Broken compass* (`brujula_rota`, oddity, weight 0.3, capability `POINT_TO_SECRET`, never `STEER` or `NAVIGATE_STREAM`). "La única brújula que nunca te manda pa'l Norte." / "The only compass that never sends you to el Norte."
- **Mapa sin norte** / *Map without north* (`mapa_sin_norte`, oddity, weight 0.1, never `REVEAL_LAYOUT` or `REVEAL_ROUTES`). "Una X, {pista} y una rosa de los vientos torcida. Se nota que lo dibujaron con una brújula que no sirve." / "An X, {pista} and a crooked compass rose. You can tell it was drawn with a compass that doesn't work." Each peer fills the `{pista}` slot with the hint phrase for the kind of spot where this run's compass hides (the kind of the spot's nearest feature; table below), never the island or the cell.
- **Sombrero de yarey con cinta roja** / *Yarey hat with a red band* (`sombrero_cinta_roja`, wearable, head, weight 0.3, heat gain ×0.7, no weather knocks it off). "Yarey de verdad, cinta roja sencilla y barbiquejo: a este no se lo lleva el viento." / "Real yarey, a plain red band and a chin cord: the wind won't take this one." One per cay, whoever takes it first. Later, everyone present unlocks it as a cosmetic for future runs (no stats from run start).
- **Llegaste tarde** / *Too slow* (`nota_llegaste_tarde`, text, handwritten, one entry picked at random when the chest opens). Every entry is written by someone alive who left minutes ago and is coming back on Thursday; the hat's owner appears only in the last one. No entry has a swear, so the soft bodies stay empty (already clean). Each entry gives its heading, then its body:
  1. `llegaste_tarde` (*Llegaste tarde* / *Too slow*): "Llegaste tarde, mi hermano. Aquí el que no madruga no coge ni la nota, y esta te la dejé por lástima. Vuelvo el jueves." / "Too slow, mi hermano. Around here, whoever doesn't get up early doesn't even get the note, and I left you this one out of pity. Back on Thursday."
  2. `decomisado` (*Acta de decomiso* / *Seizure notice*): "Contenido: DECOMISADO. Motivo: tesoro sin factura. Para reclamar, traiga el carné, tres fotos y el tesoro. Oficina cerrada; vuelvo el jueves." / "Contents: CONFISCATED. Reason: treasure without a receipt. To file a claim, bring your ID, three photos and the treasure. Office closed; back on Thursday."
  3. `la_cola` (*¿Quién es el último?* / *Who's last in line?*): "Pa'l tesoro hubo cola. Yo marqué, me fui a resolver una cosa y cuando volví ya no había ni cola. Ahora voy a marcar en otra. Vuelvo el jueves." / "There was a line for the treasure. I marked my place, went off to resolver something, and when I got back there wasn't even a line. Now I'm off to mark my place in another one. Back on Thursday."
  4. `ni_el_norte` (*Sobre la brújula* / *About the compass*): "Si llegaste con esa brújula, felicidades: te perdiste igualito que yo. Con ella dibujé el mapa. Por eso aquí no hay na'. Ni el Norte. Vuelvo el jueves, si la brújula me deja." / "If you got here with that compass, congratulations: you got lost just like I did. I drew the map with it. That's why there's nothing here. Not even el Norte. Back on Thursday, if the compass lets me."
  5. `el_sombrero` (*Sobre el sombrero* / *About the hat*): "Ese sombrero tiene dueño, y no eres tú. Dijo que volvía por él. Yo vuelvo el jueves, a ver quién llega primero. Mientras, póntelo, que este sol no perdona. Pero no le cojas cariño." / "That hat has an owner, and it isn't you. He said he's coming back for it. I'm back on Thursday; we'll see who gets here first. Meanwhile, put it on, this sun doesn't forgive. But don't get attached."

The map's hint phrases (`spot_hints_es` / `spot_hints_en` in `secret_tuning.tres`), by spot kind. A pick-up's kind is its glyph's `group`; any kind not listed takes `default`:

| Spot kind | `{pista}` (es) | `{pista}` (en) |
| --- | --- | --- |
| `palm` | una palma | a palm |
| `flotsam` | un reguero de cosas que trajo el mar | a mess of junk the sea brought in |
| `hut` | un bohío sin techo | a hut with no roof |
| `beach` | un pedazo de playa | a stretch of beach |
| `dune` | una loma de arena | a hill of sand |
| `tide_pool` | un charco entre las piedras | a pool among the rocks |
| `workbench` | un banco de trabajo | a workbench |
| `raft_site` | un buen sitio pa' armar una balsa | a good spot to put a raft together |
| `default` | algo que no se entiende | something nobody can make out |

The hat is a plain Cuban yarey hat with a red band. No name, emblem or line from any franchise appears with it, in any file, text, art or prompt.

## Counts

12 water, 26 food, 10 plants, 28 tools, 30 materials, 9 wearables, 17 oddities, 9 keepsakes, 18 texts = **159 item definitions** in `game/resources/items/`, more than the tables above list (`el-fardo` added the bale; `la-nevera-a-la-deriva` added the can of beer; `el-hotel` added the cups of pool water and boiled water; the 16 added by `balsero-lore`: 11 items, 2 keepsakes, 3 texts; the 4 added by `secret-cay`: 1 wearable, 2 oddities, 1 text; `content-batch-3` folded the coco plum into hicaco; `content-batch-4` added the conch horn).
