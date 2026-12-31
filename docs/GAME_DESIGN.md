# 90 Millas — Game Design

Version 1.0 · November 2026 · Reviewed and consolidated from the original design doc.

## 1. Pitch

You are Cuban balseros. Your raft breaks apart off the coast at night, and you wash up on a sandbar with whatever you could hold. Ninety miles of open water, sharks, storms and the *guardacostas* stand between you and land. Every island is a problem: survive it, then find a way off it. Reach the other side, and the ending depends on who you brought with you.

A 1–4 player co-op survival roguelite. Real-time, 2D top-down pixel art, built in Godot 4.

## 2. Decisions

| Item | Decision |
| --- | --- |
| Genre | Survival roguelite, island-hopping crawler |
| Players | 1–4 online co-op (host and join; through Steam's invitations too in v2, the plan is `docs/v2/steam.md`); solo is the same game |
| Engine | Godot 4.7, GDScript |
| View | 2D top-down pixel art, 16×16 tiles |
| Where it runs | v1 on Windows; Android as version 1.5, right after it, with touch controls and playing together with friends on Windows; the iPhone after v2 (owner, 2026-12-22) |
| Time model | Real-time, Don't Starve Together pace; a full day is 12 real minutes |
| Run length | 6 islands and 90 miles on every path (`la-travesia`: sandbar, coast cay, three reef cays and the final bar, then land; the journey is data in `journey.tres`), inside the 60–90 minutes aimed at. `los-rumbos` (2026-12-13): a stop can be a fork the run seed deals, where the party picks its heading at the arrow post (§3 "Every run is different"); a fork changes which island a stop is, never how many. `el-faro` (2026-12-13): the first fork, island 4, offers the reef or the lighthouse key. `el-manglar` (2026-12-13): island 3 deals two of the reef, the mangrove key and, less often, the rocky key (`el-reparto`, 2026-12-16). `la-piedra` (2026-12-13): island 4 deals two of the reef, the lighthouse, the rocky key and the mangrove key, and of what island 3 offered only the reef can come again. `el-carguero` (2026-12-14): island 5 deals two of the reef, the storm key and the shipwreck reef. `las-noventa-millas` (2026-12-13): island 6 is the final approach on every run, a sandbar the last tide takes in 360 s, at mile 70. The secret cay is an optional detour that never counts as one of them (`ISLANDS.md` "Secret: El cayo sin norte") |
| Language | Spanish original; English keeps key slang |
| Rating | Mature: swearing, political satire, danger |
| Tone | Dark comedy with real stakes; Cubans laughing at the worst day of their lives |
| Era | The present day. 1994 and the earlier waves (1965, 1980) live in found texts, wrecks and older characters' stories, never in the run's date; see `docs/LORE.md` |
| Backend | v3: AWS Bedrock (Claude Haiku 4.5) for key dialogue; Lambda + API Gateway |

## 3. Core loop

1. **The opening.** The libreta's first page says who you left behind and what you promised them, and each player starts with the kit of the oficio they picked (§10). The shipwreck scene, with one of three floating items to grab, is not built yet.
2. **Wash up.** Players land on the first cay, scattered along the shore, and must find each other.
3. **Survive.** Manage thirst, hunger, heat, energy and morale through a day-night cycle.
4. **Explore.** Scavenge, meet NPCs, find texts, discover the island's escape routes, one to four.
5. **Prepare.** Gather materials, finish quests, wait for the right weather or patrol gap.
6. **Cross.** A short open-water sequence: sharks, currents, storms, searchlights.
7. **Arrive.** The next island, farther out and harsher. Repeat.
8. **Finish.** Reach land. The ending plays based on who made it.

### Every run is different

- Islands are generated fresh each run from chain templates (see `ISLANDS.md`).
- After the coast the route branches (mangroves, reefs, storm keys). You cannot see every chain in one run. `los-rumbos` (2026-12-13): each stop of the journey is a pool; the run seed deals what a stop offers (usually two islands), the same on every peer. On an island before a fork, a driftwood arrow nailed to a post stands by the raft, three cells or a little more from her site, two clear of her as she lies drawn and off the water's edge (`la-flecha-aparte`, 2026-12-23), and the notice row names the islands offered. Anyone holds interact at the arrow to turn the party's heading to the other island; the last turn stands, and once any crossing leaves the island the heading holds, because the whole party goes on to one island. With one player it is the same post. The forks arrive with the new chains: the first (`el-faro`, 2026-12-13) is island 4, the reef or the lighthouse key, its well and its tower the breath before the far chains. Then island 3 (`el-manglar`, 2026-12-13): two of the reef, the mangrove maze and, less often, the rocky key (`el-reparto`, 2026-12-16); the maze is roots that slow every errand but hide the party from the patrol and keep the sun off. Then the rocky key (`la-piedra`, 2026-12-13) joins island 4: each run is dealt two of the reef, the lighthouse, the rock and the mangrove (of what island 3 offered, only the reef again), so no run sees them all; the rock has no shade but a cave, no water but the rain in its pools, eggs guarded by gulls, and cliffs to fall from. Then the shipwreck reef (`el-carguero`, 2026-12-14) joins island 5, each run dealt two of the reef, the storm key and the wreck: a long rock with a freighter's hull aground on it, its broken deck the only shade, its galley and camp the party's luck, El Tigre in the water round it.
- The seas between the islands are dealt from the run's seed too (`la-misma-mar`, 2026-12-22): each crossing by the island it leaves, its route and the try, so the same run meets the same seas, and a party sent back to try again meets another one. The sky, the number of riders and what the party does still change what a sea does to them.
- The order of NPCs, found texts and events is shuffled. Each important NPC turns up only on some islands (`CHARACTERS.md`); their lines react to what has happened so far (handwritten in v1 and v2; AI-generated in v3, §16).
- **La clave** (`la-clave`, v2). A run's number is said with four words from a list of 256, the same in both languages (*guagua mango chancleta bolero*), and any other phrase is a trip too. The run menu and the summary show and copy them; a friend types or pastes them with «Tengo una clave», alone in the oficio window and, with friends, the host in the lobby. A word heard wrong is named and nothing opens. (Daily runs, which use the date, and challenges are still to come: `docs/v2/daily-seeds-challenges.md`.)
- New content for v2 (sea neighbours, somebody who has your raft, prices at the forks, places to land and more) is planned in `docs/v2/new-content.md`; nothing of it is built.

## 4. Survival meters

Thirst is the main pressure; everything else makes it harder to manage.

Rates are per real minute (one in-game hour is 30 real seconds, see §5). The numbers were retuned in the `survival-meters` change and are provisional until the Milestone A playtest; `game/resources/survival_tuning.tres` holds them, per real second.

| Meter | Max | Drains from | Restored by | At zero |
| --- | --- | --- | --- | --- |
| Thirst | 100 | 6/min at rest; ×2 in direct sun (day phase, on land, no shade), ×3 swimming instead of the sun, ×0.9 at night; alone in the run ×1.2 at every hour and nothing off at night (`a-solas`); +0.25/s while working the raft | Coconut 15, rain cup 25, still cup 40 (a solar still or the pot distilling seawater), well 30 | Health drains 2/s |
| Hunger | 100 | 3/min, ×2 while crafting or swimming | Crab 20, fish 30, eggs 10, sea grapes 5 | Energy capped at 50, and health drains 0.2/s (`la-travesia`) |
| Heat | 0 (cool) → 100 (rises; decided 2026-11-05) | Rises 45/min in direct sun between 10:00 and 16:00, ×2 in scorching calm; at sea as on land: the toldo shades a raft's deck, and island-pressure's sea cap of 59 is off since the toldo shipped | Falls 45/min in shade, in water or outside 10:00–16:00; 0 at night | At 100, sunstroke until heat drops below 60: blurred screen, speed −40% |
| Energy | 100 | Swimming 3/s, building 1/s (the raft's work cost), running 0.5/s | Sleep by a fire or under a roof (+21 per hour of the clock, kept whatever ends it; `el-sueno-cunde`), meals (+10), a siesta or lying down to wait for the dark (+12 per hour), and a breather: 5 s with hands off the controls, then +0.5/s up to 25 (el-respiro) | Collapse: can only crawl, and works the raft at a quarter speed |
| Morale | 100 | Loss of ally −30 (it hits every living player), −5/min at night with no teammate and no lit fire within 5 tiles | Teammate within 5 tiles +2/min, fire +5, a Músico's song 0.2 to 0.3 a second while it plays, found text +10, keepsake | Below 20: hallucinations: fake islands, fake voices |
| Health | 100 | Attacks, thirst, poison (−20 over 30 s), bleeding (6/min until 120 s after the latest wound; never the last point, so it never downs or kills) | Food and rest: +6/min ashore while hunger and thirst are both 50 or more and nothing still hurts, +12/min more in a siesta or asleep while hunger is above 20, each point for 0.25 hunger; hot food (+5 to +15); sábila (+5, stops bleeding), noni (+10) (`bien-comio-y-dormio`) | Downed (solo: last stand) |

What that means for one player of a party starting full at dawn: thirst lasts 1 day (12 min) working in the sun all day, 1.2 days half in the shade, 1.45 days resting in the shade. Alone in the run it lasts 0.75 days (≈ 9 min), 0.95 and 1.15. Hunger lasts 2–2.8 days, and an empty stomach then takes a full health bar in 500 s. Standing in the midday sun brings sunstroke after 133 s (67 s in scorching calm); half sun, half shade never does on a normal day. Heat never costs health (provisional).

**Getting well** (`bien-comio-y-dormio`, 2026-12-22). A hurt player who eats, drinks and lies down is back in shape before the next night: from 30 health, a siesta, one roast fish and half a night by a fire give more than 85. It is paid in food, so health is one more thing to fish for. On your feet, hungry or thirsty (under 50) or with a wound still open, nothing comes back; lying down, only an empty stomach (hunger 20 or less) stops it. At sea nothing comes back.

**Downed, not dead.** A player at 0 health is downed for 90 s plus their downed-timer bonuses (Experiencia +5 s per level, the +10 s point boost), still losing thirst and hunger. Teammates can drag them to shade and give water to revive them at 30 health; with nobody left standing who could come, their own cup does it (`en-el-suelo`, 2026-12-23). The goal line tells a player on the ground what gets them up and the seconds left. An unrevived player dies. A dead co-op player watches a living teammate instead of their own body, switching between them with A/D, ←/→, the D-pad or the mouse wheel. Once a run, a dead friend comes back with the others as they land on the next island: 30 health, the other meters at half, and nothing in the bag but keepsakes and the pieces of the secret (`coop-networking` "A dead friend comes back once"; owner, 2026-12-22). The second death is for the rest of the run, and the run is over when everybody is dead; a rider waiting on the next island's shore watches the same way. A solo death goes straight to the summary (`ui-shell` "Spectating a teammate").

**Last stand (solo).** A player with no other living player in the run (solo, or the last one alive) is not downed at 0 health: they get a last stand of 12 s on land plus the same bonuses (island-pressure, 2026-11-23), lying where they fell, and can drink a reviving cup they carry, a coconut included, to stand at 30 health. At sea, where nothing can be used, the bonuses alone count: on run 1 that is death at once. The Medalla de la Caridad's one free revive per run stands its holder at 30 health instead of going down, a last stand or death, solo or not.

**Alone.** Every meter works for one player (provisional numbers). A lit fire within 5 tiles keeps a lone player company at night, so the night drain stops; a fire also shows to patrols. One player playing half in the sun gets to the second nightfall on the sandbar on 6 of its 7 coconuts (`a-solas`, 2026-12-23; it was 2 days on 4 of 7: a run leaves on the first night, and a careful lone player should end that day thirsty). Nobody shares the work, the shade or the watch, so whoever is alone in the run is a fifth thirstier and the night gives no rest from it. For a party, and for the last one left of it, the night takes a tenth off (it took half until the final check, when four careful players landed seven runs in ten).

**Drinking seawater** restores 10 thirst, then drains 30 over the next two minutes. Desperate players will do it anyway. That is the point.

**Feeling a hit** (`damage-feedback`, owner 2026-11-14). Each player's game works out hits and drains from the health it already receives, so nothing new is sent.
- **A hit** is health lost at once: a shark's 25, a crab's 5.
  - The hurt body is drawn white for one frame, then blinks for 0.6 s, on every screen.
  - On the screen showing that body's meters (your own, or the teammate you watch while dead):
    - the screen edges flash red, stronger for a bigger hit, with a floor so a crab's 5 still shows, at most three times a second;
    - the Salud bar shows the lost part in pale red, holds it 0.4 s, drains it over 0.5 s, and shakes by 1 px.
  - No number floats for a hit.
- **A drain** is health lost over time: thirst at 0, drowning, manzanillo. It only ticks the lost part down and glows the Salud frame dim red until 1 s after the last loss.
- **A meter that jumps at once** floats its change over that body on every screen ("+15 Sed", in the meter's colour, or "+6 Sed" when only 6 fit), and its bar lights the gained part and flashes once.
- **A status that clears** floats "Sin sangrado".
- **"Comodidad"** in Ajustes: "Reducir destellos" turns every blink and flash (lightning included) into a steady light, a tint or nothing; the screen shake has its own setting; the words read in a run can be large; and holding the key can break free of a grip instead of tapping it.

**Reading the HUD** (`hud-window-kit`, owner 2026-11-14 and 2026-11-15). The HUD sits on dark rounded windows, cream paper for notes, all in the game palette (`ui-shell` "Shared theme").
- **The meters** read Salud, Sed, Hambre, Energía, then Ánimo and Calor only while they matter (`la-travesia`, 2026-12-08): Calor hides at 0 and comes back the moment heat rises; Ánimo hides at 80 or more unless it is falling. Each row is a label, a thin bar in the meter's colour and the value. A label turns orange at 50 (heat at 50) and red at 25 (heat at 75), where the bar's frame and the value pulse. Calor is a thermometer: its empty track is tinted by zone, with small notches at 50 and 75.
- **Trend marks** (`la-travesia`) sit left of each value: one small down arrow while the meter falls at about its resting rate, two in orange while it falls fast (Sed in the sun or swimming), a green up arrow while it rises; Calor is the other way round, orange while it rises. Nothing shows while a meter is steady, slower than resting or reads 100; Sed keeps its one arrow at night, which takes little or nothing off (`a-solas`). The marks never blink.
- **Status rows** show under the meters only while they apply: "Insolación" (a sun icon and a bar that empties as the player cools from 100 to 60, beside the sunstroke blur) and "Sangrando" (a drop icon and a bar of the bleeding time left, the same on every screen).
- **The clock row** sits top-centre: the day count ("Día 2", never reset by travel), a strip of the day from dawn to dawn with a marker, the time left before dark beside a moon mark (orange from dusk; at night, the time to dawn beside a sun mark), and the phase word: Amanecer, Mañana, Mediodía, Tarde, Atardecer, Noche.
- **The journey row** under it (`la-travesia`) is the run's one progress figure: "Milla 20 de 90" and a track of the 90 miles to scale, a pip per stop (cream behind, yellow where the party stands, dark ahead) and a green land mark. At sea the miles advance with the crossing and a marker sails the track. Arriving in a new act shows its name for 4 seconds ("Los cayos").
- **The objective row** under that names the goal in voice and follows the party: "Arma la balsa: 0/6 madera" (what the raft site holds plus what you carry), "Lleva to' pa' la balsa", "Dale a la balsa: 40%", "Espera la noche pa' zarpar" while a patrol boat would see a daytime launch, "La lancha: 1/4 clavos" and "Vete en la lancha" while the party works on another way off, the island's launch line ("Zarpa pa'l próximo cayo"), and "Aguanta hasta tierra" at sea. It hides while a note is open and never names anything secret. With friends, each one is sent for a different part of the raft and the crew list says who is after what; whoever has nothing left to do reads, now and then, of something that helps (`ShoreJobs`).
- **The raft-site arrow** points at the raft site, or at the way off the goal is about, from the edge of the view while it is off screen; while the goal is a roof against the hurricane it points at that roof (one the sea will not reach), stands over it once it is in sight, and under cover it is gone.
- **The hut note** on the sandbar, a sign left by an earlier balsero, says where Florida is, what the raft takes, and to set off at night or in a squall.
- **The raft chip** (`la-travesia`) sits under the meters whenever the party has a raft, ashore and at sea: "Balsa 70/120", a pip for each fitting a raft can take (ten today) and a thin bar; cream, orange under 50 (the launch warns) and red under 30 (the launch is refused). At sea the crossing's strip leaves the integrity to it and shows only the leg's track.
- **Teammates** sit top right, one block each: the name, a chip in their clothing colour, a small health bar over a thinner thirst bar (`la-travesia`) and their state ("Cayó", "Murió", "Sin conexión"). They go by the place each has in the party, so the list has the same order on every screen, and that place and its colour are kept from one evening to the next with the same host (`cual-es-cual`, 2026-12-23). The same colour marks a friend everywhere: the name beside their arrow (with two or more friends on the island, while they are on their feet; the arrow itself is one colour for all, and another for whoever is down), their shape on the map (a square, a disc, a diamond or a triangle, by their place) with their name in the legend, and their name over their head while they are hurt or cannot be told by their clothes (in the water with another friend about, in the dark, in the fog). Whoever picked no look is never dealt a friend's hair.
- **The strip** keeps its slots. Small digits give a stack's count or a tool's uses (orange on the last use), the number key shows only on the selected slot, a slot whose use would be refused now is dimmed, and the mouse gets a tooltip with the item and its verb. When something would not fit, the thing's own prompt says so before the press ("No te cabe: suelta algo.", "Pesa mucho: suelta algo."), and clean water from a well, a catcher or a still is drunk on the spot (`no-te-cabe`, 2026-12-22).

## 5. Weather and time

A day is 12 real minutes: dawn (1), day (5), dusk (1), night (5). One in-game hour is 30 real seconds and the clock reads 06:00 when dawn starts, so the day phase runs 08:00–18:00, dusk 18:00–20:00 and night 20:00–06:00 (provisional, `survival-meters`). Midday, 10:00–16:00, is the middle 3 real minutes of the day phase. The HUD's clock row names 08:00–10:00 "Mañana" and 16:00–18:00 "Tarde", so the day phase never reads as the day count's "Día" (`hud-clarity`).

| Weather | Effect | Tell |
| --- | --- | --- |
| Scorching calm | Heat ×2, no wind for sails, clear horizon (binoculars work, but from 10:00 to 16:00 only with sunglasses on) | White sky |
| Trade wind | Sails work, raft drifts east if unsteered, heat ×1. Blows 3 minutes after every squall, and some mornings on its own: 1 in 4 on a reef, 1 in 13 on the coast cay, never on the sandbar (`el-alisio`) | Palms lean; the weather window reads "Brisa" |
| Squall | 2-minute storm: raft damage, fire goes out, patrols stay in port | Dark line on horizon 1 min before |
| Fog, "Neblina" (`la-neblina`) | 2 minutes at dawn or nightfall, 8 tiles of sight. Patrols, searchlights and the cutter see nobody; lookouts and binoculars show nothing; the still gets no sun; sharks at sea hunt by smell (none by chance, one more by blood). 1 in 3 on the mangrove, 1 in 4 on the lighthouse and the shipwreck, 1 in 5 on the reef and the rocky key, 1 in 10 on the coast cay | Grey creeps in from the screen's edges for 15 s |
| Hurricane (storm key only) | Environmental boss: survive the night, rebuild. Built (`el-ciclon`): 240 s of wind (a tile a second west), harm out in it (0.5 a second), a surge of three rings, fires out, stills taken, an untied raft smashed; nothing leaves until the trade wind | The weather window counts down 150 s from the landing; the family's grandmother warns you at her door |

**El barómetro** (`squall-pressure`, 2026-12-10). A squall is no longer a roll at each phase. The host keeps a hidden pressure that does not rise in a run's first 4 minutes, then rises every second of open sky, faster with each island reached (0.14 a second on the first, 0.24 on the sixth), and breaks into a squall at a goal between 80 and 120 picked from the run seed. After a squall it starts again from zero, 3 minutes later. So one always comes (the first between about 13.5 and 18.5 minutes into a run), never two in a row, never at the start, and the same seed gives the same squalls. 90 s before the horizon line the local player feels it and says so ("Me 'tá doliendo la rodilla. Viene agua."), a far rumble plays and the weather window reads "Viene agua" until it falls: two and a half minutes to tie down, light nothing, or get the raft to the water. Numbers and lines are in `game/resources/squall_pressure.tres`. Solo is the same.

Tides flip every half day. Low tide exposes reef paths, tide pools and the man o' war; high tide floods mangrove paths and lets the repairable boat float.

Built so far (`mareas`, 2026-12-10): the tide turns four times a day by data (low 09:00 to 15:00 and 21:00 to 03:00), read off the one clock on every peer. At low tide the first tile of shallows beside every beach is dry sand; at high tide it floods again. A reef's cave has an inner chamber that is dry only at low tide, with a cache in its floor; whoever is still in it when it floods loses energy and morale, may lose what they hold to the water, and swims out. A mark beside the clock and a painted staff by the chamber show the tide and its next turn. At low tide a tide pool may hold a crab until the water comes back, and a man o' war is left lying on the sand, where it still stings; at high tide the mangrove's seaward edge floods. Boats do not float with the tide yet.

Night has no sun (thirst ×0.9 beside the shade's; for a player alone, the same as the shade's) but it is dark. Searchlights, crocodiles and crabs come out. Players need a fire, which the patrols can see.

**El norte** (`el-norte`, 2026-12-13). The reefs' own clock. On island 3 and every island after it, the longer the party waits with a raft on the beach (the stay the coast guard's vigilance counts), the more a norte builds: level 1 at 2 minutes ("Mar picado"), level 2 at 4 ("Norte nublado") and level 3 at 6 ("Norte duro"). A bigger party's levels come later by half of each for every player past the first (four players: 5, 10 and 15 minutes), counted from the players alive when the island began. From level 2 the sky closes over: the solar still and the drying rack get no sun (they keep what they had) and the screen greys. The crossing out is rolled 2, 4 or 6 ramp stages rougher (§8). Each level is told once: the local player says a line (level 1 warns of the clouds), a far thunder rolls, and the weather window reads the level until the next island, which starts calm. The point is the still: it made water renewable, so a careful player could sit out a day of lookouts and squalls on a reef; the norte gives the reefs a clock again without touching a player who does not make water. Measured with the run bot on main with the harsh review's fixes (#209; 40 solo runs, 20 four-player): the careful player who makes water wins 50% (85% with the norte off), the veteran 60% (82.5%) and the novice 0%. The careful player who does not make water (62.5%) and four careful players (65-80%) stayed over la-medida's band with the norte on or off, because the norte only bites a party that lingers. Their lever is the reefs' stock: with the reefs thinning 30% a stage (`el-recorte`, §10) every row is inside its target, careful with the still at 42.5%, careful without it 45%, four careful 50%, the veteran 50%, four veterans 65% (the cap) and the novice 0%. Numbers are data in `norte_tuning.tres` and `party_tuning.tres`, provisional until a playtest.

## 6. Resources and crafting

| Resource | Where | Used for |
| --- | --- | --- |
| Driftwood | Any beach, more after storms | Raft, fire, spear shaft |
| Inner tubes, plastic jugs | Wreck lines, flotsam | Raft flotation, still, water storage |
| Rope, fishing line | Wrecks, lobster traps, fisherman | Raft lashing and mends, fishing |
| Tarp | Wrecks, camp ruins | Sail, shade, rain catcher |
| Coconuts | Palms (climb, or knock down with a machete) | Water + food |
| Crabs | Beaches at night, tide pools | Food (cook or raw with risk) |
| Fish | Shallows (spear), deep (line) | Food, bait for turtle |
| Bird eggs | Rocky keys, nests | Food; gulls defend them |
| Sea grapes, coco plum | Dunes | Light food, no thirst |
| Aloe, noni | Dunes, mangrove edge | Heal sunburn and cuts |
| Unknown fruit | Everywhere | Food or poison until identified |
| Nails, resin, cloth | Wrecks, camps | Upgrades |
| Keepsakes | Found texts, NPC gifts | Morale, run modifiers |

**Crafting** happens at a workbench (any flat rock or wreck table). Recipes are data (`.tres`). Core recipes: raft (6 driftwood + 2 tubes + 3 rope), solar still (plastic jug + nailon, set on the ground; `agua-dulce`), spear (driftwood + knife), rain catcher (tarp + 4 sticks), sail (tarp + mast + rope), mirror signal (any mirror), fire (3 driftwood + dry grass + friction or lighter).

**Fire without a bench** (`fire-anywhere`, 2026-12-08). A *fogatica* is made anywhere on dry ground by holding E with 2 driftwood and 1 tinder in the bag: 12 s and 10 energy by friction, 1 s with a lighter. It is not made in water or within 1.5 tiles of the raft, its site or another structure. It burns 150 s, half a night, and leaves nothing. Any fire in its last 60 s burns low and takes 1 driftwood for 90 s more ("Echarle leña a la candela"). It does everything the bench's fire does: +5 morale when lit, company at night within 5 tiles, crabs stay out of its light, and patrols see it. Every reef has 2 dry grass in the scrub and 8 driftwood against the raft's 6, so the first fogatica is free and every stick after it comes out of the raft or a mend. A squall puts any fire out after 5 s.

**Identification.** Each unknown plant shows a look the run draws for it ("fruta roja", "hongo blanco") until someone eats it, a Médico sees it, a trader sells it or a text names it. Manchineel always looks like a small green apple and burns you from the inside. Once one player learns a plant, the party knows it, and every player keeps it for later runs.

**Using an item** (`damage-feedback`). The row above the selected item says what its use does, built from the item's own data:
- "Sed +15 · Hambre +5 · Energía +10 · Calor -20" for a coconut, which counts as a meal;
- "Sed +15 (cabían 6)" when only part fits, and "Sed +15 (no cabe)" when none does;
- "Cura quemadura, sangrado y picada · Salud +5" for sábila.

A use that would change nothing is refused with a reason and spends nothing:
- "No tienes sed.";
- "'Tás entero." (sábila at full health);
- "No hay na' que curar.";
- "A Papo no le hace falta.".

It counts as changing nothing only when every meter it raises is within 1 point of full, every status it cures is absent, and it has no other effect. A coconut is still drunk when you are hungry, and a conch still leaves its horn.

**Durability.** Tools wear out. The raft loses integrity on each crossing to what its riders do not dodge, plug or shoo (§8 "Playing the crossing"; measured on a 75 s coast crossing: about 70 for a rider who does nothing, under 10 for an attentive one, a squall's 30 aside) and more in squalls; a plank caught at sea mends 10, and on land it is repaired with driftwood and rope. Every arrival also loosens the lashings (*las amarras*, `la-travesia`): the beached raft has 30 less, plus 5 for each ramp stage of the island it left, and a raft worn to 0 is lost. One that set out at nine tenths of its maximum or more is never lost to the wear alone: it stops at 10 (`amarras-que-aguantan`).

**Building the raft** (`island-pressure`, 2026-11-23). The raft's site is built in four stages of 30 s each, by holding E: "Amarrar las cámaras" (2 inner tubes, 1 rope), "Armar el piso" (4 driftwood, 1 rope), "Amarrar la baranda" (2 driftwood, 1 rope) and "Apretar los nudos" (no inputs). Any input can be deposited at any time, but work stops at a stage whose inputs are missing; letting go keeps the work. Each worker pays 1 energy and 0.25 thirst per second worked, so the build costs 120 energy alone (60 for a Mecánico at 2×), more than a full bar: a solo builder eats coconuts mid-build. With no energy the work goes on at a quarter speed and costs only thirst (owner, 2026-11-24), so a builder who runs out of food is slowed, never stranded. Two players holding finish a stage in half the time, or one builds while the other gathers.

**Mending the raft** (`island-stop`). Any built raft still on the island can be mended from any side of it. A mend costs 1 driftwood and 1 rope and 10 s of work (5 s for a Mecánico, half again with the pliers in hand), gives +35 integrity (`tuning-pass-1`, 2026-12-10; it was +20, and a lone winning run took 13 mends), never goes above the raft's maximum, and can be repeated.
- There is one job on a raft at a time. Anyone deposits into it and anyone works it. Choosing it in the raft's list puts in what you carry for it, and while you can take it further it has the button before the launch (`primero-el-remiendo`).
- A launch ends an unfinished job and gives the deposits back.
- A raft at 30 integrity or more can always sail on at once. Its prompt shows its integrity and warns below 50; below 30 the launch is refused until it is mended (`la-travesia`): the button opens the raft's list instead, and says "La balsa no aguanta otro viaje: primero el remiendo." There a fitting is laid only with all its materials at hand, so nothing ever keeps the mend out.
- **Fittings** (`island-stop` PR 2) are worked the same way at the work point, once each per raft:
  - **Clavazón:** 4 nails and 20 s. It adds 20 to the raft's maximum and to its integrity, so a worn 70 of 100 becomes 90 of 120.
  - **Defensas:** 1 inner tube, 1 rope and 10 s. Rocks and debris that hit take three quarters of their loss.
  - **Toldo:** 1 tarp, 2 driftwood and 15 s. The deck is shade for the riders aboard.
- Fittings stay on the raft through the crossing and its beaching on the next island, and are lost when it breaks. A raft built later starts bare. A boat (the mended launch, the skiff, the rowboats, Ramón's, the fishing boat, the family's, the guard's dinghy) tows the finished raft to the next island with them (`a-remolque`, 2026-12-22); every other way off leaves it behind, and each prompt says which.
- The sandbar's leftovers after its raft (the tarp and 2 driftwood) make exactly one toldo, and the coast cay's observation post holds the clavazón's 4 nails.

## 7. Escape routes

The reef, the rocky key and the shipwreck roll two or three; the mangrove, the lighthouse and the storm key three or four; the last bar has three. The sandbar has the raft and the swim, the coast cay the raft, and both may roll more. Routes are the "stairs".

| Route | Needs | Risk | Capacity |
| --- | --- | --- | --- |
| Build a raft | 6 driftwood, 2 tubes, 3 rope | Slow; breaks in squalls | Everyone |
| Repair the wreck | The stranded launch (reef, storm key, shipwreck) or the skiff (mangrove) + nails, resin, an oar or fuel | Quest-heavy; safest crossing | Everyone |
| Ride the turtle | Free Vieja from a net, feed her 3 fish | She dives if frightened | 2 |
| Binoculars and swim | Clear weather (in the scorching calm, from 10:00 to 16:00, sunglasses on too), 100 energy, bandaged cuts | Sharks, exhaustion | Each swimmer |
| Tarp sail | Raft + sail + trade wind | Wrong wind drifts you east | Raft-sized |
| Follow the dolphins | Find the pod at dawn under a clear sky, swim with them (75 energy each) | Low; timing only | Everyone, swimming |
| Signal a fishing boat | Fire at its two night hours, mirror at noon | Boat may not stop (it does for a cliff fire or the conch horn); patrol may see fire | Everyone |
| Ride the Gulf Stream | Compass + charts + navigator skill, among those aboard | Fast; easy to overshoot | Raft-sized |
| The floating almendrón | A rusted 1950s car with its drive shaft: 4 drums, 4 rope, 6 nails, 4 driftwood, a propeller, and a fuel jug per crossing | Fastest and loudest: starting it is heard 25 tiles away (a patrol boat in sight and that near always hears it); a squall swamps it (×1.5 damage); the fuel jug is contested | Everyone |
| The board | A rental surfboard rigged with a sail (board, tarp, hardwood, 2 rope), trade wind, no bleeding; one board per rider | Fastest and loneliest: sharks ×1.3, drift ×1.5; a squall or shark dumps the rider; the board is lost on arrival | One rider per board |

The turtle's two-seat limit and the swimmer's energy cost are intentional: a 4-player party often has to split routes and meet on the next island.

The almendrón and the board are rolled extras on a few chains (`ISLANDS.md`), never an island's guaranteed route: the raft stays guaranteed wherever they appear. One player can finish either one alone: the car's pliers, propeller, nails, drums and fuel are all on its island, and the board's shack always holds a board plus the tarp, hardwood and rope for one sail (at the yacht graveyard the board lies on a sunken yacht instead). Tomás refuses the board as he refuses rafts; Marisol and Alfredo cannot swim, so only the car takes them. A car that comes through its crossing whole lies off the next island's landing with its fittings, and one fuel jug laid on that island sails it again; a sunk car stays on the bottom, and on the journey's last island the car goes down at the shore (the notice row says so): the last crossing is never the car's.

## 8. The crossing

A 60–120 second sequence on a scrolling sea (30 to 60, before the ramp's seconds, with the board, the car, the Gulf Stream or the tarp sail). Threats roll by distance from Cuba and weather: reef sharks follow blood; a squall line forces you to tie down; searchlights sweep from a cutter on the early chains; the Gulf Stream pushes east on the crossings that leave a mid or far island (1 tile/s; the coast is sheltered, and the last crossing rides the Strait's own current): anyone aboard slows the drift to 0.25 tile/s, and a *Maestro*, Navigation 2 or a compass with charts cancels it (the secret *Brújula rota* and *Mapa sin norte* never count as either, `ITEMS.md` "Secret items"). Drift pushes you sideways (up to 40 tiles, then the current carries you past the island: everyone lands where they were headed, 30 energy down, and the raft is lost to the sea) but never makes the crossing longer (`la-corriente`). A car rides high and is hard to fall off (sharks ×0.6) but draws more trouble (threats ×1.2: more rocks and debris, a likelier squall). A board is its own small vessel: each rider has one (integrity 60) and it has no lashing, so nobody ties down on a board. A squall hits every board and dumps every board rider; a rock or a shark hits one board at a time, in turn through the riders, and a shark dumps that board's rider. A rider climbs back onto their own board as below, or a teammate on their own board pulls them onto it, and at 0 the board breaks and its rider swims the rest. Only a raft is ever beached on the next island: the board is lost on arrival, and a car that came through whole floats off the landing, waiting for a fuel jug (§7). Board riders land 10–20 tiles apart instead of within 5, so a party finds each other on the next beach; a solo rider has nobody to look for. Falling in the water costs energy and attracts sharks; a swimmer climbs back aboard alone by holding interact for 3 s at the edge, or a teammate pulls them in 2 s. The raft takes damage; at 0 it breaks and everyone swims the rest or drowns, unless a rider in the water floats it again: once a crossing, 2 driftwood lashed into the wreck with a 4 s hold at its deck bring it back at 20, and everyone climbs aboard (`a-flote`). A second break is final; boats and boards never float again.

Swimmers in the water lose energy every second, moving or not (3 a second, times the route's drain factor: 0.4 for binoculars-and-swim, so a solo swimmer at 100 ends a 60 s crossing with 28); at 0 energy they drown at 10 health a second. Falling in costs 10 energy.

**Playing the crossing** (`crossing-gameplay`, decided 2026-11-15). Every beat is warned before it lands and can be answered by one rider, so a solo crossing is played, not watched:

- **Paddling.** A rider aboard holds interact at the paddle on the deck's west or east edge (on a board, beside it) to slide the vessel that way: 1.5 tiles/s, 2.25 with two or more on one side, the two sides subtracting, never more than 6 tiles from the line. When nobody paddles, the current pulls it back to the line at 0.5 tiles/s, so a rider who does nothing sits on the line and meets every beat in it. Paddling is not drift: coast drift stays 0 and the Gulf Stream rule above is untouched.
- **Rocks and debris** come down a lane from the sea's north edge, 5 s before they reach the deck, and hit only where their lane overlaps the vessel (a rock is 2 tiles wide, debris 1, the raft and the car 4, boards the whole row): a rock −40, debris −5. A row of boards takes each hit on the next board in turn, as above. A swimmer a rock passes over is cut (−15 health and bleeding, so the shark's first choice); debris takes 5.
- **Leaks.** Debris that hits a vessel also opens a leak on the half of its deck nearer the debris (on a board, on that board): it drains 0.5 integrity a second until a rider aboard that vessel, untied, holds interact on it for 2 s. At most 3 are open on one vessel.
- **The ropes** (`jalen-parejo`). Four ropes hold the raft's deck, one near each corner, slack when it leaves. Whoever has free hands holds interact at one: 8 s alone, 3 s with somebody else on it. Each tight rope takes a tenth off the next hit, the squall's too (30 becomes 18 with the four), and that hit leaves them slack again.
- **Flotsam.** Coconuts, driftwood, rope, plastic jugs, cloth, the odd inner tube and planks drift down lanes 2 to 5 tiles off the line. A rider aboard holds interact for 0.3 s as a piece passes within 1 tile of them, or a swimmer touches it: an item goes into their inventory (a full one leaves it in the sea), a plank is lashed on at once for +10, up to the route's full integrity (a raft launched at 70 can be mended to 100). What a rider is given at sea and has no room for (a gift, a landed fish, a mat's fish) floats beside the deck for 6 s, like what slips a hand that falls in (`lo-que-dice-la-mar`). Items still cannot be used at sea. The one exception is the fogón's pot (`fogon-a-bordo`): a raft fitted with the fogón carries its stove to sea as it was on the beach, lit or cold, with the pot on it (the one it was made with, unless somebody took it back). A rider aboard holds interact at the stove for 1 s to eat a portion straight from the pot. The first portion cooks the stew and needs the stove lit, and the rest wait in the pot for anyone aboard. Nothing enters or leaves an inventory, so nothing more goes in the pot out there. The squall puts the stove out, it is never relit at sea, and what is left lands with the beached raft.
- **The shark** is told 5 s ahead by its fin circling 1 tile off one side; a rider aboard who holds interact on it for 1 s before the strike shoos it off. When a press reaches several jobs, it goes to the fin, then a swimmer to pull, then flotsam, then a leak, then the fogón's stove, then a paddle, a rope or the lashing, whichever is nearer.
- **The crossing HUD** sits top-centre under the day phase: a strip from island to island with the vessel at the share of the crossing gone, "A nado" for swimmers (a vessel's integrity is on the raft chip, §4), and short shouted lines for the squall (30 s and 10 s before its hit), a fin and a leak.
- **A fitted raft** (`island-stop`):
  - It sails at the integrity and maximum it had on the beach, and planks stop at that maximum.
  - It is drawn whole, worn or breaking by the share of that maximum it has left.
  - The defensas take three quarters of every rock and debris that hits (the reef line's rocks included), never of a squall or a shark.
  - The toldo makes the deck shade: a rider aboard at midday takes thirst at 6/min instead of 12 (alone in the run 7.2 instead of 14.4) and their heat falls instead of rising, where a bare raft brings sunstroke at about 67 s in calm weather.
  - By night the farol lights the deck, and a rock or debris is called 1.5 s sooner, a lookout's 2 s if somebody is on watch (`lo-que-dice-la-mar`).
  - Only a raft takes fittings.
- **The sea of a run** (`la-misma-mar`). The host deals a crossing's length, squall, sharks, beats and extras each from dice of its own, all from the run's seed: a squall already in the sky changes the squall and nothing else. A run put down and gone on with meets the sea it would have met, so closing the game does not buy a better one.
- **Somebody on the water.** From the crossing that leaves the coast cay on, a castaway, a turtle in a net, a dolphin pod or another raft may drift by, each on a chance of its own (12, 10, 10 and 15%, the first three 2% more with each ramp stage). Never on the first crossing, which teaches the raft; on the second, one time in five, because the cutter that closes the coast clears its part of it. The first island is a field of the encounter (`from_island`), because the sandbar and the coast cay share ramp stage 0 (`desde-el-cayo`, 2026-12-22: until then nobody was met before the third crossing).
- **Pacing.** The host rolls no beat in the first 6 s, puts the first between 6 and 9 s and then one every 3 to 9 s (the 9 s ×0.9 for each rider past the first), with rocks, debris and flotsam weighted 0.12, 0.20 and 0.68 on the coast. Each ramp stage (`la-travesia`) makes the crossing 8 s longer (never past 120 s, which the final crossing runs), moves those weights by +0.03, +0.03 and −0.06, and adds 0.1 to the shark's 0.5 chance (the norte, §5, adds 2, 4 or 6 stages to the crossing out of a reef the party waited on); in the flotsam table a coconut weighs 1 and a plank 0.5 of 10.25, so the sea no longer feeds or mends a party. The squall's blow (the 15 s after its hit, when paddling runs at half speed) holds no rolled beat, and a rock or debris falls in the 10 s before a hit, so tying down early costs a dodge. Every crossing ends with the reef line: two rocks 10 tiles apart, 4 s before the end, with the gap within 3 tiles of the line.

## 9. Threats

Full lore and behavior specs in `BESTIARY.md`. Summary:

| Threat | Behavior | Reference archetype |
| --- | --- | --- |
| Reef shark | Circles; strikes when you bleed | DCSS shark frenzy |
| Moray eel | Hidden in reef holes; ambush | Brogue eel |
| Barracuda school | Swarm shiny objects | Brogue jackal pack |
| Portuguese man o' war | Passive drifting trap; the sting hurts and speeds up thirst for 30 s (*Picao*) | SPD / Brogue traps |
| Land crabs | Night thieves; steal from stashes; pinch whoever stays beside them, 3 times a crab at most (`tuning-pass-1`), and never a captive | SPD sewer crab |
| La cangrejera | From island 2, an announced night raid out of one nest per island: bites and steals carried food; water, the raft, a fire or an empty bag keep it off, the hurricane keeps it in, and the nest grows each night until kicked in | DST hound wave and spider den |
| Seagulls | Steal food and flee; the same species rides the final crossing as the *galleguito* | Brogue monkey |
| Mosquito cloud | Energy drain at dusk | Brogue / DCSS gas |
| American crocodile | Drags you under in still water | Brogue bog monster |
| Guardacostas | Patrol routes, searchlights, shore squads, capture | Brogue stealth/noise |
| Weather | Environmental pressure | Brogue terrain effects |

**Bosses**, one per chain: the guardacostas cutter (coast), the old crocodile (mangroves), the tiger shark (reef), the hurricane (storm key), the Florida Straits (final crossing).

### Guardacostas and stealth

The human threat on the first two or three islands, fading as you head north. Patrol boats run fixed routes; at night a searchlight cone sweeps beach and water. **A raft launch is watched** (`island-pressure`, 2026-11-23): by day (dawn, day and dusk) the guard sees every raft launch from a patrolled island, even with its boat beyond the horizon, so balseros leave at night, outside the searchlight's cone, or into a squall, when the boats are in port. With the raft ready, a player in shade can lie down until dark and the day passes in seconds while everyone rests (`la-espera`). A seen launch does not start, spends nothing, and the boat comes onto its lap nearest the raft and lands its squad on the launcher. The launch prompt warns first ("De día te ve la lancha." / "Sal de noche o con turbonada."; at night "La luz te 'tá alumbrando."). The guard can be fooled (`candela-lejos`): while the squad is ashore for smoke or a noise of the players' own and has spotted nobody, no boat sees a launch more than 12 tiles from it. A swim is not a launch. A spotted swimmer is chased (2× swim speed, deep water only) and hauled aboard after 2 s alongside; the shallows, land, a dive or a 10-tile gap break the chase. An alert on land (a player spotted ashore, smoke or noise) lands a shore squad of three by dinghy, which searches the island for three minutes: every lit fire first, then the last known position, then a random walk. A caught player is walked to the dinghy on the landing beach; a teammate frees them with a 1 s hold while no soldier is within 3 tiles. When the squad leaves while someone is still free, it takes its captives along: they wait out of play with only their keepsakes (their secret items stay on the beach). A minute later Rodríguez has no gas for the transfer and sets them ashore again where the party landed, having drunk, the bag empty but for a jabita (two milordos and a compote, once an island) from the station's cook (`sin-gasolina`, 2026-12-22), if a friend is on their feet on the island with no squad or raid about; if the party leaves first, they land with it on the next island. When the last free player is caught (a solo player always is; downed and dropped teammates go along), *La captura* plays with Rodríguez on every peer, staged: black bars slide in, the HUD gives way to a scene panel with Rodríguez's portrait (a player's plea shows that player's own figure), the view frames the boat that made the capture, and each line is held long enough to read (1 s plus 1 s per 15 characters) with a blinking arrow where a press skips. A party with a standing Maestro or Médico at morale 60 or more is released at the next cay, once a run, keeping everything (released from the last island, the run ends); otherwise it restarts the previous island, regenerated from the run seed, keeping its items except fire sources (keepsakes always stay), each player having drunk and eaten at the station and with its cook's jabita, two milordos and a compote (`agua-con-azucar`, 2026-12-23; not when caught again on the same visit); after landing, each player who lost something is told what in the notice row ("Te quitaron: Fosforera"). Meters and the clock carry on, and the islands reached never count an island twice. On island 1 the party restarts island 1 the same way. Every outcome ends with Rodríguez off to port with the acta (`el-acta`, 2026-12-12): the patrol of the island the party lands on stays away for 5 minutes, so nothing laps, lands a squad or sees a launch until its horizon warning brings it back. On a visit a capture began, with no crossing since, a second capture whose check fails does not send the party back again: Rodríguez won't sign two actas so close together, takes the fire sources and sets the party down on that island's landing beach with the island as it is, and his boat goes to port again. The secret cay is never the previous island (a party caught after the detour restarts the island it left for the cay), and a regenerated island never places a secret piece the run has already spawned (`ISLANDS.md` "Secret: El cayo sin norte"). Caught on the final crossing, the run ends: *Devuelto*. Stealth is a skill: crouching in brush, diving, hiding in mangroves and putting out fires all count.

## 10. Characters and co-op

### Backgrounds

Each player picks a background at the start (`oficio-cierto`, 2026-12-12: "Jugar a solas" asks it before the run, and each player picks it in the lobby); it sets a small kit, a skill (fishing, building, medicine and navigation grow with use; the Músico's and the Ex-militar's stay as they start), one recipe only it knows and one mild manía. The oficio window shows all four, and each line says only what the game does.

| Background | Starts with | Skill |
| --- | --- | --- |
| Pescador | Fishing line | Fishing: faster catches, better luck at the trap |
| Mecánico | Pliers, 4 nails | Building: rafts, mends, fittings and every other repair (a boat, a well, a generator) at twice the speed |
| Médico | 2 aloe, 2 rags | Medicine: better healing; in good spirits, talks the guards round after a capture, once a run |
| Maestro | Nautical charts | Navigation: holds the course at sea; in good spirits, talks the guards round after a capture, once a run |
| Músico | Coconut maracas | Morale: songs on the maracas lift the party |
| Ex-militar | Machete, military belt (two more slots) | Stealth and combat: a second longer to spot, fights and forced locks carry half as far, steps stir animals half as much, hits harder |

The kit is handed once, as the run sets the background (a rejoin hands nothing). The Pescador's knife of the first design stays the sandbar's first find; the Maestro's notebook and the Músico's guitar were never built, so they carry the charts and the maracas. El Recomendado, opened by a landed run, starts with nothing.

Any player can do anything; backgrounds do it better. Solo uses the same base numbers as co-op but for thirst (§4, "alone in the run"), and any background can finish a run: every island set up for one living player has at least one escape route that needs no background skill and no starting item.

### Co-op rules

- Host-and-join, up to 4. Host is authoritative.
- A raft needs everyone's materials; crafting a shared project pools inventories.
- Downed players can be dragged, revived with water, and fed.
- Morale is shared: losing a player hits everyone.
- Hands (`coop-hands`, provisional numbers in `party_tuning.tres` and `crossing_tuning.tres`; each rule's solo case is in its spec):
  - **Hand-over.** Hold the give button (G, gamepad Y) for 0.4 s to hand one unit of the selected item to the standing teammate within 1 tile. The host moves it; a teammate with no room or at the weight limit refuses ("Papo no puede con más peso."), unless it is a cup and they are thirsty enough for all of it: then they drink it from your hand. Keepsakes stay with their owner and nothing changes hands at sea. With nobody that near the same hold sets the whole stack down, solo too; on a crossing it goes over the side, floats there 6 s and sinks (`bota-algo`).
  - **Revive pays.** Standing a downed teammate up gives the reviver +15 morale. The revived player comes back at 30 health with no other penalty.
  - **The downed cost.** Each downed teammate drains every standing player's morale by 4 a minute until they are revived or die (the −30 for a death stays). Solo: a last stand is not downed, so nothing drains.
  - **Vigía.** A rider who stands at the bow of their deck for 2 s, untied and not paddling, is the lookout: the whole party sees each fin, rock and debris 2 s sooner and the squall's lines come 2 s sooner. Solo: the one rider can watch, but not watch and paddle.
  - **Achicador.** A rider who has just plugged a leak plugs the next within 10 s in 1 s instead of 2. Solo: the same.
  - **Who needs it more.** A drink or a meal you are about to take while your own meter is over 60 and a teammate within 5 tiles is under 25 reads "A Papo le hace más falta." Nothing is refused.
- Difficulty scales per head (`la-travesia`): island consumables (coconuts and food pick-ups) ×(1 + 1.0 per extra player, a full share a head; `la-sequia`, it was 0.8 from `tuning-pass-2` and 0.6 before), the reef's seep gives 2, 3, 4, 5 cups, and the raft asks 2 more driftwood and 1 more rope per extra player (each island with a raft site holds that many more). Reefs thin 30% per ramp stage from the first reef, never under a fifth of the party's share, which holds from island 5 (`el-recorte`, 2026-12-13; 20% per stage from the first reef in `la-sequia`, 20% per stage past the first before that, and 10% before `run-bot`): a lone player's grove holds 4, 2 and 1 coconuts on a reef at islands 3, 4 and 5 and the seep 1 cup on each, and four players keep 4 coconuts of a grove of 5 and 1 seep cup on a reef at island 5 (island 6 is the last bar, with no palms and no seep). The late reefs are short of water on purpose: the solar still, the pot and the rain catcher (`agua-dulce`) are how a player who learned them gets through a long stay. The sandbar holds 7 coconuts for one player (`tuning-pass-1`; 14, 21 and 28 for 2, 3 and 4). The secret cay is never scaled: its handmade contents are the same for 1–4 players and it has no patrols (`ISLANDS.md` "Secret: El cayo sin norte").
- **A quién le toca** (`a-quien-le-toca`). Two players side by side ashore can play rock, paper, scissors with the give key and an empty hand: "El que pierda va por el agua." The loser says so with a joke, both gain 4 Ánimo once in four minutes, and it decides nothing else. Solo: none of it.
- **Ahí te va** (`ahi-te-va`). The give key throws one unit to a friend up to 6 tiles away, in the way the player looks. Free hands catch it; a friend at a job or asleep gets it on the head ("¡En la cabeza no, que la uso!") and it lies at their feet. It never hurts. Solo: the key sets the stack down.
- **Al bate** (`al-bate`). A coconut, a noni or the old baseball thrown to a friend with driftwood, hardwood or the shovel oar in hand is a pitch: the attack button bats it as it arrives, near the moment far, early or late to the sides, and whoever stands under it calls the out. Not swinging is catching it. 4 Ánimo once in four minutes for who hits, pitches and catches; the hit is heard 4 tiles around. Solo: none of it.
- **Los nombretes** (`los-nombretes`). The summary leaves each player with a nickname for what they stood out in ("Correo Aéreo: lanzó 14 cosas. Aduana investiga."), never the same for two. It gives nothing. Solo gets one too.
- **El polizón** (`el-polizon`). A friend who joins while everybody else is at sea turns up on their raft ("¡Un polizón!"), or waits on the next shore when there is no place aboard; with somebody still on the island they appear there. Everybody reads who came. From the second island on a newcomer brings what the raft asks for one more player: 2 driftwood and 1 rope, once a run.
- **Seguir sin Papo** (`seguir-sin`, 2026-12-27). When everybody else waits on the next shore and the one still ashore has left the keyboard ("En la luna"), those who wait may go on: Papo's screen calls him for 30 s, any key of his stops it, and with no answer he lands with the rest, alive and with his bag, and reads what happened when he comes back. Solo: the game waits for its player.
- Voice chat is not built in; players use their own. Quick-chat wheel with eight Cuban phrases, chosen so that two friends with no call and no keyboard can still agree (`sin-llamada`): *¡Dale!* (yes), *¡Dame agua!*, *¡Cuidao!*, *¡Ven pa'cá!*, *¡Espérate!*, *¡Ayuda!*, *¡Gracias, asere!*, *¡Vámonos!*; what and where the danger is, pointing says. A quick press of the same button points (`mira-pa-lla`): everybody ashore sees the spot marked and what lies there named, or an arrow to it at the edge of their view. A phrase said out of view shows at the edge too. The dead have their own three keys (ánima), and ashore they may go on as a small crab until they come back (`de-cangrejo`): it walks near the living, carries one small loose thing, warns and tells jokes. Solo has none of it.

## 11. NPCs

Full backstories in `CHARACTERS.md`. Important NPCs (handwritten in v1 and v2, AI dialogue in v3) are **Ramón** the fisherman, **La Vieja Caridad** the lighthouse hermit, **Yunior** the kid, **El Capitán Rodríguez** (guardacostas), and the rescued balseros **Dayana**, **Papo** and **El Chino**. Minor NPCs use handwritten lines.

Rescued balseros join your party as AI companions (like Brogue's freed captives). Each needs something to survive the trip and each changes the ending.

**Built first (`first-voices`):** Ramón stands on island 3 whichever cay it is (beside the lobster traps on a reef, by the old camp in the mangrove, by the flotsam line on the rocky key), in his cove on the coast cay when La Esperanza II lies there, and on the last island; standing there, nothing can hurt or hunt him. A held interact opens a talk on the talking player's HUD only, and nothing pauses. The first talk introduces him and his question about a blue raft; later talks rotate. His favours are each done once a run and shared by the party. The first: 2 driftwood from the talking player mend a trap, and he pays 1 lobster, 2 rope and how to salt a fish. Then, on island 3, his four traps pulled from the shallows pay 3 rope and a crossing in La Esperanza II. His son's photo, for whoever finds it, pays a bidón and the *Nudo del pescador*, and he comes along. One player can do it alone. After the first talk the player's libreta gains a line about him. His lines, the favours and where he stands are data (`resources/npcs/ramon.tres`, `resources/dialogue/ramon_*.tres`); from one run to the next he only remembers the faces he has met (`te-conozco`).

**The first companion (`papo`):** Papo stands beside the launch on an island that offers the wreck (island 3 or later: a reef, the storm key or the shipwreck reef). One talk and he joins. He walks after the nearest player, wading the shallows and waiting at the shore for a swimmer, and never blocks anyone. He crosses on any vessel with room after the players, and lands beside them. His thirst drains ×1.5. He swigs from a flask, and a player holding any fresh water (boiled and the pouch too), a coconut, suero or rum fills it with a held interact. A dry flask sinks the Ánimo of everyone near him, and parched he dies. A raft built, fitted or mended beside him, and the wreck's bailing, take half the time. Landing with him makes *Todos*; losing him puts his flask on the empty chair in *Los que llegamos*. All his numbers and lines are data (`resources/npcs/papo.tres`, `resources/dialogue/papo_*.tres`).

**Dayana (`dayana`):** a nurse with a broken ankle on one reef cay of islands 3 to 5, picked from the run seed by the companion lot (each companion rolls its chance and picks one island; the lot always places at least one, though a party that steers to another cay may miss them, and at most three stand in a run, Papo by his wreck counted). One talk and she joins, limping at half a walk; no swim can take her until a player holds out an aloe and a rag to splint the ankle. The aloe lies near her once she asks, and so does the rag where the island and the party have none (`con-que-cumplir`). A player resting within 6 tiles of her heals, 30 health over a full night's sleep. Landing with her, she calls everyone's family in *Todos*; lost, her rag and aloe lie on the empty chair. All data (`resources/npcs/dayana.tres`, `resources/dialogue/dayana_*.tres`).

**El Chino (`el-chino`):** a seller of black-market internet cards crouched in the coast cay's scrub (island 2) when the companion lot picks him, or in the roots of a mangrove key when he has stood nowhere else that run. One talk and he joins. Beside him (6 tiles) a patrol takes 1.5 s longer to spot a player (3.5 s instead of 2). A lit fire within 6 tiles of him at night frightens him: his badge asks for it out and everyone near him loses 0.1 Ánimo a second, so a party sleeps under a roof, lights the fire away from him or sleeps cold. Landing with him, he has the last word of *Todos*; lost, his unused card lies on the empty chair. All data (`resources/npcs/el_chino.tres`, `resources/dialogue/el_chino_*.tres`).

**What each one gives (`vale-la-pena`, 2026-12-22):** taking somebody along costs a couple of drinks and a meal a run, and each gives back something the player can feel. Papo aboard plugs leaks by himself and beaches the raft with two fifths less wear. Beside Dayana a player who is up gets 0.1 health a second back, beside Doctor Alfredo 0.2, fed or not. 45 s into each island with their badge asking for nothing but a refill of the flask, and again every 180 s of a long stay (six an island at the most), Yusnavy tosses the player a coconut, Ramón a pescado salao or a coconut, and Yunior a stick, a coconut, nails, a rag, another coconut or a rope, by turns; Marisol two coconuts (one from her and one from *el polizón*), every 300 s. El Chino's stealth, Tania's forecast, Tomás's routes, Yusnavy's stones and rope and Alfredo's plants are as before. All data (`CompanionData` "What it gives"). The run bot measures it (`--companions=papo`).

**Companions eat (`la-jama`):** every companion with meters gets hungry as a player does, at its share of a ration: Marisol eats for two (×1.25), Tomás little (×0.75), Yunior half when he comes. A full companion lasts about 33 game minutes; starving, it loses a little health every second and does not heal, and starved it dies. A player holding food beside it gets "Darle de comer a …" and hands one over with a held interact; it gains what the food would give a player. It turns down raw, rotten and unknown food, the sea's food in a red tide and anything when it is nearly full, each with a line of its own, and what its flask takes stays drink. The nineties' carne rusa it eats, if the player carries something to open the can (`lo-que-dice-la-tarjeta`). Its badge has a hunger bar beside the thirst bar and says "Tiene hambre" at 30 or less, and it says so out loud once as it gets there. Its meals wait aboard, as its thirst does. All data (`CompanionData`, `companion_badge_tuning.tres`, each companion's talk file).

**Yunior (`yunior`):** a twelve-year-old alone on a cay, on his own roll outside the companion lot: 4 runs in 10, on one island of 2 to 5, crouched in the scrub or the dunes (never counted toward the lot's three). Found starving (hunger 15), he greets a player and asks for food; he joins only when a player hands him food he will eat, which he eats as he joins, and the standing figure's prompt reads "Darle de comer a Yunior" while the player holds food. He walks after the player who fed him first while that player is alive and ashore, the nearest otherwise, and the next to feed him while his feeder is gone takes over. He eats at half a ration, has 60 health and a small flask (40), takes no seat (the full turtle still carries him) and swims at most 12 tiles, so the swim crossing leaves him. A reef shark or El Tigre within 6 tiles of him ashore makes him shout and costs every living player 10 Ánimo, once a shark each landing. Left behind, everyone loses 20. If he reaches land, the ending is *El Niño*; lost, his phone lies on the empty chair of *Los que llegamos* and *Solo* ends on the goal he drew in the sand. All data (`npcs/yunior.tres`, `dialogue/yunior_talk.tres`).

**Yunior's errands (`los-encargos`):** while he travels with the party, a solar charger lies beside the flotsam line of the first island from 3 that has one, and his uncle's Russian watch beside an empty raft from island 4 or on the drowned man of the shipwreck reef, once a run each (an island that loads without him neither gets them nor counts); what has not been given out by the last cay lies in its wrack (`con-que-cumplir`). A joined companion takes its own favours at its talk point, as a standing NPC does; food, drink or a cure in hand come first. *El teléfono*: the charger carried is handed over ("Darle el cargador a Yunior"); on the journey's last island he gives his mother a missed call (one ring: no credit to talk), once a run, at the landing or as the charger is handed over there. *Tío*: the watch held out is the truth ("Darle el reloj del tío a Yunior"): it is his, and the teller loses 15 Ánimo; carried with anything else in hand, the talk is the lie ("Decirle a Yunior que no lo has visto"): the watch is kept (it trades for 4) and he keeps waiting. The truth can still come after the lie, never the lie after the truth. The endings read them: in *El Niño* his phone finds signal and his mother's message, told he wears the watch, lied to he looks out to sea for a blue cap; in *Devuelto* his mother's call reaches the cutter's deck; lost in *Los que llegamos*, the empty chair's phone has the charger plugged in.

## 12. Found texts

Bottle notes, journals, wet letters, radio fragments and wall graffiti. They carry lore, hints and the political voice of the game. Important texts (each once a run at most, and most on one kind of cay, so a run finds only those on its way; handwritten until v3, then AI-generated and reacting to your run) include **La libreta de Ramón**, **El diario del Período Especial**, **Las cartas de la Yuma** and **La lista**.

**La libreta** (la-travesia, v1, handwritten). The player's own text is the balsero's notebook. A run opens on a paper card with a promise: who you left on the shore and what you told them, ending on "Son noventa millas." Each island reached writes one dry first-person line under its day and mile ("Día 2 · Milla 20"); a teammate's death, a badly worn raft and a night arrival are answered, the death always with respect. Landing reads the libreta back, adds a line written on land and answers the promise; a death shows it unfinished in the summary. The last line of the last run waits on the sandbar for the next balsero, *pa'l que venga detrás*. It is local to each player, never pauses play, names nobody and needs no teammate. Lines live in `game/resources/dialogue/libreta_lines.tres`. The run menu's "Libreta" (`libreta-page`) opens it at any time: the promise and every line so far on the left page, and on the right the route: a mark and its miles for each stop, the acts' names, land at the top and the party in red. The island itself is on the run menu's "Mapa" (`el-mapa`): what this player has seen of it, or all of it while someone carries the charts.

## 13. Endings

Decided: multiple endings, based on who you saved and how.

| Outcome | Ending |
| --- | --- |
| Everyone who came along made it (at least one companion joined; somebody met and left where they were is no loss) | *Todos.* The whole group walks up the beach together. |
| Two or more survivors, but not *Todos* (someone who came along was lost, or nobody joined) | *Los que llegamos.* Reunion on the pier; a chair stays empty. |
| Only one survivor (any party size, solo included) | *Solo.* A long silent walk. A phone call home. |
| Whole party captured on the final crossing | *Devuelto.* Fade on the deck of the cutter. Ends the run as a loss (counts as a death) and unlocks a keepsake. |
| Secret: Yunior reaches land | *El Niño.* A different voice reads the credits. |
| The whole living party sits in the empty chair at the storm key's family's house | *Los que se quedan.* They live there. No landing and no loss. |

Survivors are the players and companions who reach land. The first match wins, in this order: *Devuelto*, *Los que se quedan*, *El Niño*, *Solo*, *Todos*, *Los que llegamos*. A solo player who brought nobody gets *Solo*; one who brings a companion to land can get *Todos*.

**Los que se quedan** (`los-que-se-quedan`, 2026-12-22). Rosita asks the party to stay, and they can. Once the hurricane has passed and someone has slept a day in the family's bed, the empty chair on the porch takes a 4 s hold ("Quedarse a vivir aquí (se acaba el viaje)"). In co-op it takes every living player's own hold, and walking away takes the word back. The run counts and banks its islands' points, but the Experiencia level does not move: it is neither a win nor a death. Every companion alive has a line at the table and whoever was lost leaves a plate that stays full. The epilogue lines below do not show in it.

**Endings read** (`lo-ganado`, 2026-12-22). The profile keeps the endings whose scene its player has read. The Recuerdos page turns to "Finales": those by name, the others as "¿?" with how each is reached. The run summary names the ending and counts them, shows what the run won right under the players, ends on one thing to try next, and opens Recuerdos before "Otra vez".

**Epilogue lines.** Each ending card can carry flag-gated one-liners (data, not new endings; the selection order above is unchanged):

- *El galleguito* (flag `galleguito_a_bordo`, set when the gull perched on someone during the final crossing; every ending but *Los que se quedan*): the gull skips the line and walks up the beach, or in *Devuelto* is never sent back. It rides every final crossing out, solo included.
- *El pilote* (every landing ending, no condition): "Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros." (*Solo* says it to one). The era makes it true: landing is the win, not a legal guarantee.
- *El almendrón* (flag `almendron_a_bordo`, the car was used this run): the key and the gas smell are all that is left. In *Devuelto*, if the car was sunk at sea (`almendron_hundido`), the car stays on the bottom.

**The picture.** Each ending's scene is read over a still picture drawn from the run (las-estampas), the way a story's last page has its drawing: the ground in the game's own terrain art at the ending's hour, the vessel the party landed in, and the people who made it in their own looks (the living players in the summary's order, then the companions who arrived). *Todos* walk up the beach at dawn, backs to us, with the galleguito ahead when it came; *Los que llegamos* stand at the root of a pier facing us beside a row of white plastic chairs, one per loss, each with what that companion left on it (Alfredo's pills, Dayana's aloe, Papo's flask, Ramón's son's photo...) and a bare one for each dead player; *Solo* stands at a pay phone at dusk at the end of their own footprints; *Devuelto* crouch on the cutter's grey deck at night under the coast guard, Florida's lights along the top; in *El Niño* the kid stands at the waterline in front. The scene's lines run as subtitles low on the picture; then the shade comes down and the libreta is read back as before. The picture is drawn on each peer from its own summary and changes nothing in the game.

## 14. Roguelite progression

Permadeath per run: a solo death ends it, and in co-op it ends when everybody is dead (a friend can come back once, above). A solo run can be left and gone on with another day from the shore of its island; the health and the things lost there stay lost, most of the thirst, hunger and energy spent there comes back (`la-obra-perdida`), and a death takes the run with it. Between runs you unlock **memories**: keepsakes you can start with.

**The same number, the same answers** (`la-misma-suerte`, v2): a run's number deals its islands, weather and seas, and also each loose roll (a cast, a spear, a line, a bad can, a snare's dawn, a second in the boa's coils), by the island's place, the seat, the act and which time it is. So the third cast on an island answers the same for whoever has that number and that seat, and leaving and going on is no second roll. What comes out with an hour (sand flies, mosquitoes, the night's crabs) is dealt by the day and the hour. No chance changes. It is not a promise of the same luck: two people walk differently, meet things in another order and arrive at another hour. The animals an island has at landing are still nearly the same in every run.

**What kind of trip it is** (`que-viaje-es`, v2). A run is **normal**, the **daily**, a daily **repeated** ("por amor al arte") or a **clave** (a number somebody gave). Only a normal run takes in what was won before: the sea's help, the keepsakes, the practice, the recipes, the bought help, the known plants, the quicker notes and the cross. A normal run and a daily count for everything; the other two count for nothing, and their summary says so in one line: «Este viaje no suma. Pero lo bailao no te lo quita nadie.» In every kind you keep what you know by having played: who greets you as an old friend, the lines heard, the animals and places seen, the pages read. The host says which it is, alone too, and a run put down goes on as what it was. A clave (`la-clave`) is a friend's islands, people, weather and seas with your own oficio and look; "Otra vez" plays it again, and it never holds the secret cay. Nothing a player can reach starts a daily yet.

| Keepsake | Effect | Unlock |
| --- | --- | --- |
| Foto de la familia | Morale drains 30% slower | Finish any run |
| Cuchillo del abuelo | Start with a knife | Kill a shark |
| Medalla de la Caridad | One free revive per run, solo included (`survival-meters` defines how) | Get up again after going down, with help or on your own |
| Nudo del pescador | The raft you ride takes 15% less from rocks and debris | Cross 3 times by raft, or bring Ramón his son's photo |
| Pedazo de mapa | Once a run, reveals one hidden route (15 s after landing, on the first island that hides one) | Reach the storm key |
| Casete de son | Plays a *son* without a Músico, once a day | Land as a Músico |
| Pelota firmada | Ánimo +10 to everyone near when thrown, once a day | Yusnavy reaches land |
| Llave del almendrón | Building ×1.2 for the holder | Land once |
| Pluma de galleguito | Gulls never take what the holder carries (island gulls and the final galleguito); food on the ground is anybody's | Be caught by the coast guard once |

### What a player sees between runs (2026-12-22)

Every run ends on something won, something new to read and a reason to go again. The review is `docs/reviews/2026-12-22-between-runs-review.md`; the rules it left:

- **The summary** says how far the party got on the ninety-mile strip and how far this player had ever got; then the player's own row, with a joke and a tip they have not read before; then what the run won, each thing with its picture and what it is good for. Each player goes home with a nickname for what they got up to, another each run; nobody is ranked.
- **What was just won comes along.** A new keepsake takes a free place in the bag by itself and never pushes out a chosen one; a new trade can be picked right there, before "Otra vez".
- **One goal**, something this player can already reach, on a plate over the summary's buttons, on the title screen and in the next run's libreta. What is begun by count comes first ("2 de 3"), then somebody they have just met; the rest take turns, one a run, and what asks for a loss is named only when nothing else is left. Hairs and hats still to win are not named.
- **A landing is measured too**: the fastest run, the first with people from the cays. After one, the page dares the player to try an oficio that has never landed, in one line of its own for each.
- **What was promised is not forgotten.** Each run opens on somebody left on the shore; a landing answers them, and a lost run says how things stand back there, laughing at the thing promised and never at the wait.
- **No two trips tell the same story.** The profile remembers the promise a run opens on, the libreta's lines, the jokes and the tips, and passes over what was read; each cay has lines of its own. With friends every screen says the same joke, one the host has not read.
- **There is always more to see.** "Lo visto" in Recuerdos lists the cays, the ways off and the people who remember you from one run to the next: what was seen with what it is, who was met with who they are and how many times, and the rest as "¿?" with where to look and what to look for. It never names the secret cay. At a fork the player is told which cay still has another face. A second landing is told as a second one.
- **Nobody loses an evening.** Whoever leaves a run or gives it up, from the second island on, takes what a death there would have paid them (the points, half of what was learned, whoever they met), but the sea grows no easier and no harder for it; and so does a guest whose host's game falls or who leaves it for another day; if the same run goes on, its end pays only what is new. A friend who comes back to a run gets back what they had learned in it, and the host's "Otra vez" closes nobody's summary.
- **Points always buy something.** First what helps, the five boosts; and once those are bought, what is only for the fun of it: a name for the raft, which the whole party reads, and something to fly from its pole, which goes with each player. None of that changes a run.
- **One name for each thing.** On screen the Experiencia level is "Ayuda del mar" ("The sea's help") and the points are "Puntos": "Experiencia" stood for both, and one goes up when the other goes down. This document keeps the old name.
- **Never a count of deaths**, and never a table of scores.

### Difficulty and carry-over ("Experiencia")

The game is hard from the first run: island 1 at full thirst drain, a patrol every 3 minutes, no tutorial beyond the "Cómo se juega" page (the shipwreck intro is not built yet). Most first runs end on island 2 or 3. That is intended.

What makes the next run a bit easier is **Experiencia**: when you die, you keep a percentage of what you built up, and the world itself eases slightly. The first run is brutal; by run five it is hard; it never becomes easy.

| What you built | Kept on death | Kept on a win |
| --- | --- | --- |
| Skill levels (fishing, building, medicine and navigation; morale and stealth have none) | 50% of the XP earned that run, rounded down | 100% |
| Identified plants and fruit | All of them, forever | All |
| Discovered escape routes | Not carried yet: each run finds them again | The same |
| NPC trust (Ramón, Caridad, Rodríguez) | Not built: nobody counts trust; they remember you by the next row ("¿Tú otra vez?") | The same |
| Who you have met | The runs you met them in: they greet a known face, and an old one, with other words | The same |
| Recipes learned in a run | The ones that are nobody's oficio (the manual's lashing, once it is put together). An oficio's own (Ramón's salting, the found pages') last that run, and Tito's lashing is a loan of two uses | The same |
| Map knowledge | Not carried yet: the map starts blank on each island; nothing from the secret cay or its pieces (no map knowledge, route or hiding spot) is ever to be kept | The same |
| Keepsakes | Unlocked ones stay | Unlocked ones stay |
| Hairs and hats for *Tu pinta* | Won ones stay | Won ones stay |
| Items | None | None |

Rules:
- Skills cap at level 5 per background skill and level 3 for the others; carry-over never pushes a skill above level 2 without a run that earned it (la-medida, 2026-12-12; it was 3).
- Each run also grants **1 Experiencia point** per island reached, spent between runs on the Recuerdos page on small boosts that last for good and can be given back for their points (`puntos_tuning.tres`): +10 s downed timer (twice), thirst 5% slower, start with a cup of water, start with 1 rope, start with a flint and steel. Max 12 points banked; spending is the only way to use them. The secret cay is not an island reached and grants no point.
- **The world eases a little per death, capped.** Each death adds one "Experiencia level" (max 8). Per level: thirst and hunger drain −4%, patrol period +10 s, every island lays a quarter more of its own driftwood and coconuts (rounded, for the party it lays them for; never on the secret cay, whose contents are fixed), downed timer +5 s. At the cap that is drains about −28% (×0.96 eight times; `a-solas`, 2026-12-23: it was −22%, before a lone player got thirstier), patrols at 4:20 instead of 3:00, and three times each island's own driftwood and coconuts: enough to feel the game meet you halfway, not enough to remove the pressure. A share, not a fixed number of items, so the late islands stay thinner than the early ones at every level (sin-regalo, 2026-12-12: one coconut a level made a lone player's island 6 hold nine coconuts instead of one; now three). The raft holds up better too: each level takes 5% off every hit at sea and 10% off the wear of every landing, and the last bar, which has wood but no rope to mend with, holds one rope from level 2 and two from level 6 for each player (la-mano-del-mar, 2026-12-22: the bot's novice with everything carried had gone from 14 wins in 20 to none; the owner's target for that player is 35 to 55%). The Recuerdos page says what the player's level eases, in these numbers, and that a landing takes two levels away.
- **Downed-timer rewards in solo.** For a player with no other living player (solo, or the last one alive), the downed timer is a last-stand window with a 12 s base on land (island-pressure, 2026-11-23; it was 0 s) and none at sea, so run 1 can survive one mistake on land by drinking. The +5 s per Experiencia level and the +10 s boost lengthen that window (for example 42 s on land and 30 s at sea at level 4 with the boost); `survival-meters` defines what the player can do in it, and the Medalla revive, which fires at 0 health before the window starts, so it saves a solo player even on run 1.
- Winning a run removes 2 Experiencia levels (the game gets harder again for a champion) and unlocks a keepsake.
- *Devuelto* is a loss: it counts as a death (one Experiencia level added, the death carry-over above) and removes no levels. It unlocks the *Pluma de galleguito*, a small consolation and a joke, not a power spike.
- A clave's run earns and spends no Experiencia. Daily runs (v2, not built) earn it but do not spend it.

Challenges (optional hard modes; v2, not built): no fire, permanent storm season, sinking raft from the start, patrols on every island (except the secret cay, which never has patrols; the other challenges apply there as anywhere).

## 15. Cuban voice and humor

The game speaks like Cubans talk.

| Layer | Examples | Where |
| --- | --- | --- |
| Slang | asere, ¿qué bolá?, tremendo, la yuma, resolver, la lucha, no es fácil, pincha, jeva, fula | All dialogue |
| Political references | la libreta, la cola, los apagones, el Período Especial, slogans on walls, 1994 | Found texts, NPC stories, item descriptions |
| Ironic slogans | Revolutionary slogans repurposed as item names and loading tips | UI, loading screens |
| Profanity | coño, cojones, pinga, and stronger, in the right places | Reactions, shark attacks, storms |

**Tone** (owner, 2026-12-22): "make sure the dialogs are not too depressing, lets try to keep it a bit fun. like the cubans that laugh of their problems". What happens on the Strait is serious and the people it happens to are funny about it: they laugh at their own troubles, at the system and with the quirks of whoever they miss. A sad line keeps its fact and ends on a laugh or on going on, never on silence (`reirse-de-to`).

Rules: satire targets the system, slogans and daily life, not invented quotes from real politicians. A settings toggle softens profanity. Haiku receives a style guide and slang glossary. Spanish first.

## 16. AI dialogue and voice (v3)

This whole section is v3 (owner decision, 2026-12-22; it was v2 since 2026-11-08). Until then every line is handwritten, the important NPCs and the texts found every run included, and there is no voice acting; music is in v1.

Claude Haiku 4.5 on Amazon Bedrock generates dialogue for **important NPCs and the texts found every run**, so the content players see most stays fresh. Minor NPCs, story beats, bosses and endings are handwritten.

| Item | Decision |
| --- | --- |
| Model | Claude Haiku 4.5 on Bedrock (~$1 in / $5 out per 1M tokens) |
| Cost | ~$0.0015 per line; a few cents per run |
| Pipeline | Godot `HTTPRequest` → API Gateway → Lambda → Bedrock |
| Input | Game-state JSON: island, weather, party, who was saved, items, NPC profile, run history; never a secret item or the secret cay (`ITEMS.md` "Secret items") |
| Output | `{speaker, text, emotion}` |
| Voice | Pre-generated Chatterbox (cloned Cuban voices) for handwritten lines; Kokoro at runtime for generated ones |
| Safeguards | Keys only in Lambda; per-player rate limits; cache by state hash; handwritten fallbacks offline |
| Fallback model | Amazon Nova Micro/Lite for low-stakes flavor if costs grow |

## 17. Technical plan

| System | Godot approach | Reference |
| --- | --- | --- |
| Island generation | TileMapLayer, seeded integer island shape (no floating-point noise), rule-placed POIs | SPD room builders, Brogue blobs, DCSS Shoals |
| Natural features | Mangroves, reefs, tide pools by placement rules | Brogue lakes and machines |
| Pathfinding and AI | AStarGrid2D; state machines per creature | Brogue Dijkstra maps |
| Data | Custom Resources (.tres) for items, creatures, NPCs, recipes | DCSS data files |
| Survival meters | `SurvivalMeters` component, host-synced | Original |
| Multiplayer | ENet by default behind a platform backend (net-platform); MultiplayerSpawner, MultiplayerSynchronizer | Godot docs |
| Weather and day-night | `WeatherManager` autoload driving CanvasModulate and spawns | Original |
| Stealth | Searchlight cones tested by the host as plain geometry (angle and distance; no Area2D, no occlusion), a spot meter per player, noise and smoke events on a bus owned by the session (not an autoload) | Brogue stealth, SPD guard cones, DCSS noise |
| Dialogue | `NpcTalk` picks handwritten lines from `DialogueData` files on the host; the `DialogueService` autoload (cache + fallback) is an empty stub until v3 | Original |
| Sound | `AudioManager` autoload plays ids from `sound_bank.tres`; `RunSounds`, one per peer, reads state the peer already holds | SPD `Sample`, DCSS `sound.cc`, DST hound warning |

### Sound (`sound-pass`, 2026-11-23)

The first pass was about 15 retro effects and loops, and no music; the music came later (`la-musica`, 2026-12-13).
- **Where the sounds come from.** Twelve are generated by `tools/audio/sfx.py` from `tools/audio/sounds.json`, so any of them can be rebuilt and tuned. The sea, wind and thunder are CC0 recordings from Freesound, each file approved by the owner. `tools/audio/recordings.py` trims them using `tools/audio/recordings.json`.
- **Own events are heard only by their player.** These are the pick-up, the hurt and use cues, low thirst (Sed at 25, where the bar pulses) and the compass rattle.
- **Ánimo is heard too (`el-animo-se-oye`).** Losing 3 or more at once, or sinking into a lower tier, sounds a low sagging note; a lift of 3 or more, two rising ones. A drink that also cheers keeps the one "used" sound.
- **La desbandada is heard.** A flock taking off, or a sand crab digging in, is heard by a player near enough, from its side: the warning reaches you with your eyes on the bench.
- **World events are heard by everyone.** These are the sea (louder at sea), the wind (crossings and squalls), insects at night on an island, thunder (quiet at a squall's warning, loud when it breaks), the patrol motor, the loudhailer, a hit on your raft, and arrival.
- **The patrol motor.** It swells over the boat's 20 s horizon warning and then follows the boat's distance, so the patrol is heard before it is seen. This is DST's growing hound warning.
- **The cutter (`el-megafono`).** On the crossing that meets the coast guard cutter, every rider hears it from its side: the same motor rises through its call, holds through the sweep and the chase and fades once the light has passed or lost the raft; the loudhailer sounds on each of its lines (never on the riders' own); a siren wails once when it spots the raft, the cue to paddle for the dark side; and a ram ends on the arrest line, not the arrival.
- **Sound never carries information alone.** Every cue has something you can see, so a muted player loses nothing. This follows Brogue, which has no audio at all.
- **Sound never changes the simulation.** A test runs the same run with and without it.
- **Volume.** The volume setting (Ajustes "Volumen", 0 to 100 %, default 80 %) scales everything.

### Tooling

| Tool | Purpose |
| --- | --- |
| Claude Code + ECC (`ecc@ecc`) | Agents, skills, hooks and rule packs for the daily workflow |
| OpenSpec | Spec-driven changes: proposal → apply → archive |
| Godot MCP (Coding-Solo/godot-mcp) | Run the project, read errors, create scenes from Claude Code |
| AWS MCP | Deploy and debug the Lambda and Bedrock calls |
| GitHub MCP | Issues and PRs |
| GUT | Unit tests for generation, meters, recipes |

### Build order

1. Player movement and co-op connection (2 players)
2. One handmade island with thirst, hunger and heat
3. Raft escape route and the crossing scene
4. Procedural islands and more escape routes
5. NPCs, weather, sharks, guardacostas
6. AI dialogue backend
7. Roguelite memories, endings, polish

### Reference use

All three references are copyleft (Shattered Pixel Dungeon and DCSS GPL, Brogue CE AGPL-3.0), so they are used for ideas and structure, never copied code.

## 18. Review notes

What changed from the first design doc, and why:

- **Meters now have numbers.** A design without numbers cannot be built or balanced; the values here are starting points for playtests.
- **Day length, run length and difficulty scaling are fixed** so co-op tuning has a target.
- **Backgrounds replace "roles".** Backgrounds carry starting items and a skill, which gives solo play a build choice too.
- **The crossing is its own scene.** It was implied before; it is where the game's tension peaks and deserves its own spec.
- **Endings are explicit**, including a secret one, so the "who you saved" rule has concrete outcomes to track.
- **Found texts are a system**, not a line in a table; they carry most of the political writing.
- **The faith mechanic was cut** at your request.
- **Reference material is mapped per system** so the OpenSpec specs can cite what to study.
