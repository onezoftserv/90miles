# Proposal: recetas-de-oficio

## Why

Every player knows every recipe, and only two of the six backgrounds in `docs/GAME_DESIGN.md` §10 exist as files, with no way to pick one (`PlayerBody.background_id` stayed empty outside tests). So who you are changes nothing you do, a solo player has no build choice, and a co-op party has no reason to want a mixed table. The project's DST study ("Recetas de oficio and a manía each", engagement review) asks for the cheapest fix: a few crafts only one background can make, one small drawback each, and a second way to learn each locked craft inside a run so no route is locked.

## What Changes

- **Six backgrounds, as data.** `pescador`, `mecanico`, `musico` and `ex_militar` join `maestro` and `medico` in `game/resources/backgrounds/`, each with its description, skill line and manía in Spanish and English. The Mecánico's Building skill is the one the raft and its mends already name (twice as fast).
- **Choosing one.** Ajustes has a row "Oficio: Pescador" that opens a window listing the six; the focused one shows its story, its skill, what only it makes and its manía. The pick is saved with the install (a fresh install plays the Pescador) and sent to the host when a run starts. The host checks it and keeps the first choice of the run.
- **Recipes of a background.** `RecipeData.backgrounds` (optional). Empty: everyone's. Otherwise only those backgrounds make it. Six ship, one each: Salar la pesca (Pescador), Calafateo (Mecánico: a mend for one rag), Suero casero (Médico), Agua de sereno (Maestro), Maracas de coco (Músico), Pala de campaña (Ex-militar). The bench's and the raft's lists show only what this player can make; the host refuses any other craft whatever the client asked.
- **A manía each.** One mild drawback in the background's data: a meter that wears a little faster on islands (Pescador morale, Mecánico thirst, Maestro hunger, Ex-militar energy) or a kind of work that is slower (Médico mends, Músico bench and building).
- **Learning in the run.** `EffectData.TEACH_RECIPE` is built. Ramón's favour teaches the whole party to salt the catch (one more line of his); the mechanic's page, laid once a run beside the first empty raft, teaches the caulking to whoever reads it and can be handed on. The notice row says "Aprendiste: Calafateo".
- **Nothing needed to win is locked.** The raft, its mend, both fires, the rain catcher and the refining recipes stay open to everyone; a test asserts it for every background.

## Solo

One offline player has their own background's recipe plus what the run teaches (Ramón on the first reef, the page beside its empty raft), and every recipe a run needs. The manía applies to them alone. Nothing here needs a teammate. Co-op: a mixed party covers more recipes, the page passes from hand to hand, and Ramón teaches everyone present. Tests: `test_recetas_de_oficio.gd` and `test_recetas_de_oficio_solo.gd` run with exactly 1 player, offline; `test_recetas_de_oficio_net.gd` is host and client.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Pescador | morale -0.5 a minute on islands | `backgrounds/pescador.tres` |
| Mecánico | thirst -0.6 a minute | `backgrounds/mecanico.tres` |
| Maestro | hunger -0.5 a minute | `backgrounds/maestro.tres` |
| Ex-militar | energy -1 a minute | `backgrounds/ex_militar.tres` |
| Médico | mends at ×0.75 speed | `backgrounds/medico.tres` |
| Músico | bench and building at ×0.8 speed | `backgrounds/musico.tres` |
| Calafateo | 1 rag, 10 s, +30 integrity | `recipes/raft_calafateo.tres` |
| Suero casero | 1 coco + 1 sea grape, 12 s: thirst +35, health +10, heat -10, revives | `recipes/`, `items/suero_casero.tres` |
| Salar la pesca | 1 meat, 15 s: hunger +35, thirst -5 | `recipes/`, `items/pescado_salao.tres` |
| Agua de sereno | 1 rag + 1 dry grass, 25 s: a rain cup | `recipes/agua_de_sereno.tres` |
| Maracas | 2 cocos + 1 driftwood, 20 s: 8 plays of morale +8 and noise 12 tiles | `recipes/`, `items/maracas.tres` |
| Pala de campaña | 2 driftwood + 1 rope, 25 s: a shovel oar | `recipes/pala_de_campana.tres` |
| The page | once a run, beside the first empty raft | `found_pages.tres` |

## Calls made without the owner (review after playing)

1. No background could be picked before, so the picker went in Ajustes (one row, one window) and not on the title or in the lobby: the flow "Jugar solo" straight into a run and its tests stay as they are. A lobby row is a follow-up.
2. A fresh install plays the Pescador (first in the design table). The run bot therefore plays a Pescador and still wins seed 1.
3. The first choice of a run is kept: no swapping mid-run.
4. Starting items and skill levels of the new backgrounds are left empty, as the two shipped ones had them; the design's starting kits are another change.
5. Ramón teaches the party, the page teaches its reader. The page is not used up, so it can be passed on.
6. The page is laid by a small host-side table after the island loads, not by the island generator, so no island's shape, loot or pinned hash changes.
7. The item `pescado_salao` is shared with the salting change being built at the same time (its salt and drying rack give the same item); here it is only the Pescador's shortcut at the bench.
