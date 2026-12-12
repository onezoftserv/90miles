# Design: la-practica

## What is there already

- `DataEnums.Skill` (FISHING, BUILDING, MEDICINE, NAVIGATION, MORALE, STEALTH, COMBAT) and `BackgroundData.skills`.
- `Crafter._skill_factor`: a recipe with a `skill` and a `skill_speed_multiplier` goes that many times faster for a background that has the skill (the raft, its mends and fittings and the rain catcher: 2 times for a Mecánico).
- `Oficio.work_factor`: the background's BUILD_SPEED and REPAIR_SPEED modifiers (a manía) times a song's boost.
- Sabor reads the Músico's skill. Nothing grows.

## Decisions

- **D1. A component, beside Sabor.** `Practica` is a child of every player's `Oficio` (which is a child of the `Crafter`), made in `Oficio._ready` on every peer exactly as `Sabor` is, found with `Practica.of(player)`. No new autoload, no base class.
- **D2. The numbers are one resource.** `game/resources/practica_tuning.tres` (`PracticaTuning`, its script beside the component in `scripts/crafting/`): the XP of each level, the XP of each event, the share per level of each skill, the two caps, the starting level, which pick-ups are a trap's catch, and every word. The script has no defaults.
- **D3. Levels 10 / 30 / 60 / 100 / 150 XP.** Measured against a six-island run: a player who builds each raft (10), does a handful of crafts (3 each) and a mend (5) earns about 25 Construcción XP an island, so somebody who is no Mecánico reaches the other-skill cap (3, 60 XP) around island 3, and a Mecánico (who starts at 10 XP) reaches 5 on the last islands. A crossing is 60 to 120 s, so 11 or 14 Navegación XP: level 1 after the first crossing, 2 after the third, 3 on the fifth or sixth. These are first numbers; the run bot has not been run on them.
- **D4. Caps 5 and 3, start 1** (GAME_DESIGN §14 and §10). A background's own skill starts with the XP of level 1. XP stops at the cap's XP, so nothing is banked past it.
- **D5. Events are awarded where the action already completes, on the host:**

  | Skill | Event | XP | Where |
  | --- | --- | --- | --- |
  | Construcción | bench or ground craft | 3 | `Crafter.crafted` (emitted by `_advance_station`, `make_on_ground`, and `_advance_site` for a plain structure) |
  | | vessel built | 10 | `Crafter.crafted` with a VESSEL recipe (`_advance_site`) |
  | | mend or fitting | 5 | `Crafter.crafted` with a VESSEL_REPAIR or VESSEL_UPGRADE recipe (the raft's job is a build site) |
  | Pesca | net cast with a catch | 4 | `HandWork._cast` |
  | | stern line | 6 | `CrossingTroll._land` |
  | | la nasa collected | 6 | `Nasa._on_interacted`, PROMPT_TAKE |
  | | lobster out of its trap | 3 | `WorldItem._on_interacted` when the pick-up has a harvest hold and its item is in `trap_catches` |
  | Medicina | medicine used | 5 | `ItemUser.use`, an item tagged MEDICINE |
  | | somebody stood up | 15 | `ItemUser.use`, a REVIVE on a subject who was down or in a last stand and is not after |
  | Navegación | crossing finished alive | 8 + 3 a whole minute | `Crossing._finish`, each rider not dead |

  The `Crafter` connects its own `crafted` signal, so no craft path was added. A shared build gives its XP to the player whose work finished it; the other workers get none (see "Not done").
- **D6. "Hand line" is the net cast.** There is no hand line on an island in the game today: the island's fishing is the net in hand (`HandWork`, enredado) and the line fishes from the stern at sea. Both are hooked.
- **D7. A lobster only out of a trap.** A loose lobster picked up again has no harvest hold, so dropping and taking one cannot be farmed. Medicine cannot be farmed at full health either: the host already refuses a use that changes nothing.
- **D8. Effects, one share per level, read where the number is computed:**
  - Construcción (7%): `Crafter.recipe_time` divides by `_skill_factor × Oficio.work_factor × (1 + 0.07 × level)`. It applies to every recipe the Crafter times (bench, build site, mend), not only those with `skill = BUILDING`; a fast tool's fixed time is unchanged.
  - Pesca (8%): `HandWork.hold_time_for` divides the cast hold; `Nasa` keeps the luck of whoever put the bait in and multiplies the row's odds at dawn.
  - Medicina (8%): `ItemUser.use` applies a copy of each positive health gain of a MEDICINE item with the amount multiplied. The item's resource is never changed.
  - Navegación (8%): `Crossing.throw_in` divides `fall_in_energy`.
- **D9. The Mecánico is not counted twice, and the numbers are stated.** The existing 2 times stays what the background is; the level is what practice adds, and they multiply. A Mecánico's own-skill start level counts like any level, so: level 1, 2 × 1.07 = **2.14** times (it was 2.00); level 5, 2 × 1.35 = **2.70** times. Somebody else at level 3: 1.21 times. The alternative (levels above the start only, so a fresh Mecánico stays at 2.00) was rejected: "Pesca 1" would then mean nothing for a Pescador and 8% for anyone else.
- **D10. Host-authoritative, one message.** XP is host state. `Practica._tell` goes through the session like Sabor's and the voice: `CoopSession.tell_practica` → `receive_practica` (authority, call_remote, reliable) to every other peer, with one XP count per skill (an own skill's count sent negative minus one, so the receiver knows which cap applies without being told the background, which el-recomendado keeps between host and owner). It is sent when XP changes, when the background is set, and again on `join_state_sent`; a state that arrives before the body has spawned is kept until it does, as the voice is. There is no request RPC: a client's `practise` returns 0.
- **D11. Effects read the peer's own copy.** The cast hold is shown by the client's prompt ring and timed by the host; both read the same synced level.
- **D12. Feedback uses what exists.** The line goes on `HudNotice` (the row the "Aprendiste: …" line uses), from `RunHud._bind_local`, for the local body only. A message flagged quiet (the start, a joiner) raises no line. The row is one `Label` in the run menu (`PauseMenu`), filled when the menu opens. The oficio screen is outside a run, so it shows nothing new. Short names (Pes, Con, Med, Nav) keep the row at 232 px in the HUD font.
- **D13. Voice.** Skill names are standard menu Spanish. The line is spoken Cuban: "Le vas cogiendo la vuelta" (you are getting the hang of it) and "Ya eres un bárbaro" (an ace); English keeps "bárbaro".

## Not in this change

- **Ánimo, Sigilo, Combate** have no events. The Músico's Ánimo already has Sabor; stealth and combat have no single completion point that is not farmable (crouching, a hit on a crab) and need their own design.
- **Carry-over** (endings-progression "Experiencia carry-over"): untouched.
- `EffectData.Kind.ADD_SKILL_LEVEL`, `ConditionData` SKILL_AT_LEAST and `RecipeData`'s own XP field are still not interpreted.

## Not done

- **Shared builds.** Only the player whose work completes a site gets the XP. A build site does not record who worked it; splitting the XP needs that.
- **The effect line** on the notice row (the selected medicine's "+5 Salud") shows the item's own number, not the practised one: `UseOutcome` dry-runs the item's effects without `ItemUser`.
- **The stern line** gains XP but no effect (its bites are rolled once for the crossing before anyone has cast).
- **Balance.** The run bot was not run; `tests/helpers/run_bot.gd` was off limits in this change.

## Reference games

`reference/` is git-ignored and is not cloned in this checkout (there is no `reference/` folder), so no source file of the three roguelikes was read and no file or function is named here. What follows is from general knowledge of their structure and from `docs/REFERENCE_DST.md`, in our own words. No code, data table, number, name or text is taken from any game.

- **DCSS**: skills train from the actions that use them and the species sets how fast each one grows. Borrowed: XP given by the act itself, and a background that is better at its own skill. Rejected: a shared XP pool the player aims by hand (a menu to manage mid-run) and its long level range; ours is 0 to 5 with no screen to tend.
- **Shattered Pixel Dungeon**: growth is by hero level and talent points chosen on a screen. Borrowed: a small, readable step per level. Rejected: choosing talents (v1 has no build screen in a run) and growth from kills.
- **Brogue CE**: no character levels; a run's growth is what was found and how it was spent. Borrowed as a limit: levels stay modest (7 to 8%) so finds and decisions still carry a run. Rejected: no growth at all, which is the gap the review found.
- **Don't Starve Together** (wiki page "Skill Tree", as noted in `docs/REFERENCE_DST.md` "Skill trees"): its characters earn points by days survived and keep them on the account across worlds, spending them on a tree. Rejected for this change: growth by time alive (ours is by doing) and anything kept between runs or chosen on a tree. Wiki page "Fishing": nothing taken; our fishing rules are our own from earlier changes.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 7.2).

## Risks

- Every timed craft is now a little shorter for a player with Construcción levels, and a Mecánico's from the start. Tests that pinned a Mecánico's seconds or a Pescador's cast hold were re-pinned (tasks.md 6).
- A test that crafts several things and then times another on the same body now sees the level it earned.
- One more reliable message per XP change: at most a few a minute.
