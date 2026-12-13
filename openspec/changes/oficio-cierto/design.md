# Design: oficio-cierto

## Context

The oficio screen (recetas-de-oficio) shows each background's description, skill line, own recipes and manía. The 2026-12-12 harsh review checked those lines against the code (proposal "Why"). Four of six skill lines promised abilities nobody has, no background starts with anything, the Ex-militar's stealth was a seam that returned 0, the Pescador's manía ignored the water it names, and Herencia handed every background's recipe to everyone. The choice itself lives in Ajustes.

## Reference games

- **Shattered Pixel Dungeon** — `HeroClass.initHero` gives every hero the same base (armour, food, a waterskin) and then a class kit (`initWarrior`, `initMage`, …), and `HeroSelectScene` asks for the class before the first floor. Borrowed: a small kit per background on top of a common start, and the pick as the first screen of a new run. Rejected: SPD's per-class items that exist only for that class; our kits are items any player can find, so a kit is a head start, never a lock.
- **DCSS** — `ng-setup.cc` `give_items_skills` hands a background (job) its starting equipment and skills; the job is picked in the new-game menus before the dungeon. Borrowed: the kit follows the background's skill (the fisherman's line, the soldier's blade). Rejected: DCSS's large kits; ours are one or two items so the islands still supply the run.
- **Brogue CE** — no classes: every run starts with the same pack. Rejected for us: the backgrounds are the game's only pre-run decision, so they must be felt from minute one.
- **Don't Starve Together** — the wiki's "Characters" page and each character's page list starting items and perks, shown on the character-select screen before the world loads; a perk that is not real would be noticed at once. Borrowed: the select screen shows what you carry, and each perk does something you can see in play. Nothing else taken.

## Decisions

### The kits

| Background | Kit | Why |
| --- | --- | --- |
| Pescador | Fishing line | Trolls a line on every crossing from the first one (`crossing_troll`). The design's knife is left out: the sandbar's knife is island 1's first lesson and first weapon, and a blade in the default background's pocket would skip both for most players. |
| Mecánico | Pliers, 4 nails | The nails are one clavazón fitting; the pliers force the domino lock faster and open cans. |
| Médico | 2 aloe, 2 rags | Bleeding and burns from the start, and the splint Dayana needs. The design's "bandages" are the rag (`cloth`: "Pa' guantes, vendas…"). |
| Maestro | Nautical charts | Half of what the Gulf Stream route asks besides a navigator, and a teammate who finds a compass and holds the charts is a navigator too. The design's notebook and pencil do not exist, and text finding is not built. |
| Músico | Coconut maracas | His songs are played on them (Sabor); without them a run-1 Músico had no music until he crafted them. The guitar of the design does not exist; the description now says it stayed in Havana. |
| Ex-militar | Machete | As designed. |
| El Recomendado | Nothing | Hard mode. |

The kit is handed in `Oficio.set_background`, the one place a run sets a background, after the id is set and before anyone is told, so a client hears its new bag and its background together. `set_background` already refuses a second choice, so a rejoin, a resumed client or a second ask hands nothing. Items are added unit by unit through `Inventory.add`, so a full pack takes what fits.

The bot plays the default Pescador, so its runs now carry a fishing line it never uses (0.2 weight, one slot).

### The skill lines

Each line names only what that background does that others do not, as the code does it: the Pescador's practice factor (faster casts, better odds at la nasa); the Mecánico's 2× on raft recipes; the Médico's healing factor; the Maestro as the crossing drift's navigator; the Músico's songs; the Ex-militar's Stealth, quieter fights and melee factor. The Médico and Maestro also carry the capture plea (`beat_la_captura`: a standing Maestro or Médico at Ánimo 60 or more releases the party), which was in the game and on no screen.

### The Ex-militar

`SpotMeter.stealth_level_of` was a seam returning 0. Stealth does not grow with use (la-practica grows four skills), so a background that lists STEALTH stands at `PracticaTuning.own_start_level`, the level every own skill starts at (1: +1 s to be spotted). It reads the body's background id, which is host state and also known to the owning peer, so the host and the player's own spot ring agree. His swing and hit noise is multiplied by his background's NOISE_RADIUS factor (0.5), the same way his MELEE_DAMAGE factor is read.

### The water-bound manía

`BackgroundData.drain_away_from_water_tiles` (0 = everywhere) keeps the manía data-driven: the Pescador's is 3. `Oficio.water_within` scans the square of that radius on the ground the body reads; the manía looks again every 0.5 s (`WATER_LOOK_S`), so a tide that floods or drains near him is noticed within half a second. A bare body's default ground has no water, so a test or a playground without an island still pays.

### Herencia

`Herencia.carries(id)` is true for a recipe file that names no background. `keep` stores only those, and `apply` passes over the others, so a profile written before this change stops carrying them. The run itself still teaches any recipe for that run (crafting-inventory "Learning a recipe in a run" is unchanged).

### Picked at the start

The title owns the ask: "Jugar solo" opens the oficio window over the title, and only a pick sends `solo_requested`. The shell still answers `solo_requested` by starting the run, so every test and tool that asks for a solo run directly is unchanged. The lobby gets the same window behind a "Tu oficio" row, for the host and for clients, before "Empezar viaje". The pick is saved in the install's settings, which the shell already sends when its player spawns. Ajustes keeps its row for players who want to change it from the title menu.

## Risks

- **Balance.** A kit is a head start: the Ex-militar's machete opens coconuts from the first minute and the Maestro's charts shorten the Gulf Stream route. The bot plays the Pescador, whose line it never uses, so its numbers do not move; the effect on hand play is left to the playtest.
- **Tests that read a starting bag.** Every shell-started run is a Pescador and now carries a fishing line. The full suite is run to find tests that assumed an empty bag.
