# Design: las-prendas

## Context

- `Inventory.capability_slot` already returns only worn slotted items (equipment). The gloves carry `HAND_PROTECTION` and the oyster cut's effect condition reads it (cae-mal), so worn gloves already work; what was missing is a way to get them.
- `WeatherData.binoculars: Optics` (CLEAR, GLARE, BLOCKED) is "the only binocular rule" and nothing read it. Every weather was CLEAR. The binoculars swim (`binoculars_swim.tres`) is found with binoculars in hand on a clear day and starts with them in hand on a clear day.
- `ClimateState.midday` is the 10:00 to 16:00 window, written by `WorldSky` from the one clock; the calm's own text says "El sol de 10 a 4 cae a plomo".

## Decisions

### D1. Gloves are cut from one rag at the bench, with a blade
`guantes`: cloth ×1, `CRAFT_BLADE`, 8 s, 0.3 energy/s. The item text already says "cosidos de un trapo viejo"; the cloth's says "pa' guantes". Every item recipe is made at a bench (todo-aparece), so they are made on the sandbar or the coast cay, the two islands where the dogtooth rock can lie. Rejected: two rags (cloth is scarce and also mends the sail and bandages), no tool (a rag does not tear into two gloves by hand).

### D2. The glare is the calm's, from 10 to 4
Only the scorching calm glares, and only in the midday window the heat already uses, so the rule reads off what a player already learns ("Busca sombra de 10 a 4"). The morning and afternoon of a calm day and every breeze still see. Rejected: the whole day (it would take the sandbar's early swim from most first runs), and a new weather.

### D3. One condition, read from the weather
`BINOCULARS_SEE` (appended, so saved ints stay) evaluates `WeatherData.binoculars` for the actor: CLEAR true, BLOCKED false, GLARE true outside the midday or with `GLARE_PROTECTION` from a worn item. It is a condition, not code in the route, so any later binocular use (the lighthouse, a sighting) can ask it. It sits after the clear sky and the binoculars in hand in the requirements, so a player with no binoculars is told about the binoculars first; it is also a discovery condition, because nobody sees the next cay through the glare.

### D4. The refusal names the cure
rutas-claras' row gets `route_glare`: "Con esta resolana no se ve na'. Hacen falta espejuelos." (Cuban speech: na'). It names the sunglasses because that is the only cure besides waiting, and waiting is already what the line "resolana" implies.

### D5. Fefa sells them
A comité president with a pair of tourist sunglasses on her stall fits the satire, and her stall is on the coast cay, the island before the reefs. One pair, value 4 (a wearable's category value is 3; rarer than the hat). Rejected: a POI or paraje drop, which would move the reef and island layout hashes the tests pin.

### D6. The test that guards sources reads the parajes
`test_item_sources.gd` did not read `ParajeData.loot`, so oysters (laid by the dogtooth rock since los-parajes) and wild tobacco (the monte) still sat on its waits-on list. It now counts a paraje's loot when the paraje dresses some island or chain, early when it dresses a bench island.

## Reference games

- **DCSS:** `player::can_see_invisible` (player.cc) folds worn rings and armour properties into one sight check that every caller asks. Borrowed: one check (`binoculars_see`) that reads the weather and what is worn, asked by the route rather than written into it.
- **Shattered Pixel Dungeon:** `MagicalSight` and `Blindness` (actors/buffs) change what the hero can see while they hold. Borrowed: sight as a state that comes and goes with a cause the player can read. Rejected: a buff with a timer; here the cause is the clock and the face.
- **Brogue CE:** `updateVision` (Time.c) recomputes what is visible every turn from light and darkness. Borrowed: the answer is computed when asked from the world's current state, never stored.
- **DST:** wiki page *Desert Goggles*: worn on the head, they let a player see through a sandstorm that otherwise shrinks the view. Borrowed: a worn item that lifts a weather's sight penalty. Wiki page *Cactus*: picking it hurts the bare hand. Borrowed: a harvest that hurts without protection (already cae-mal's). No names, numbers, text or art from DST.

## Risks / Trade-offs

- A first run that finds the sandbar's binoculars on a calm midday must now wait for 16:00 or a breeze to swim. The line tells them so; the run bot's seed-14 run is unchanged (`test_run_bot` passes).
- The glare is evaluated on the host from the host's clock, like every route condition; clients read the refusal line it sends.
