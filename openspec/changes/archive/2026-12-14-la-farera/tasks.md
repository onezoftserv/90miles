# Tasks: la-farera

## 1. Generic pieces

- [x] 1.1 `NpcKeeper._pay`: a favour's reward whose conditions fail for the payer is skipped (scopes as `ConditionCheck.all_hold`), the rest is paid (design D3)
- [x] 1.2 `ConditionCheck`: NPC_IN_PARTY through the companions' group (`CompanionState`: a node of the session reporting that id, alive) (D8)
- [x] 1.3 `NpcTalkPanel`: a line whose speaker is another NPC of the catalog shows that NPC's name and portrait (D7)
- [x] 1.4 `NpcTalk.entry_of(line_id)`; `NpcChoices` role (the host's offer record in `note_said`, called by the keeper with the lines it says, the panel on `talk_finished`, the host-checked `ask`, effects, next lines) and `ChoicePanel` (a `HudHoldPanel`), its words in `hud_text.tres`; the keeper adds the role; a trading NPC keeps its trade panel (D5)

## 2. Caridad

- [x] 2.1 `hair_caridad` (tools/art/companions.json, its LookPart .tres, licence line) and `scenes/npc/looks/caridad.tres` (body_woman, the tee and shorts in a faded navy ramp) (D11)
- [x] 2.2 `items/carta_de_caridad.tres` and its icon (tools/art/item_icons.json, licence line) (D4)
- [x] 2.3 `npcs/caridad.tres`: the keeper's house rule with the drums' lay, *El queroseno* (drums ×2; the lamp; the medal gated on a standing Maestro), *La carta* (asked in turn, the lamp's flag on its step; the letter and its flag), her ending roles and `ending_flags`; `bidones_caridad` haul in `crafting_tuning.tres` (D1-D4, D10)
- [x] 2.4 `dialogue/caridad_talk.tres` (greet and the Maestro's, chat, prompts, the favours' states, the Alfredo variants with their two choices, told and kept, the endings' states) and `dialogue/caridad_libreta.tres` (D1, D6, D10)
- [x] 2.5 `npcs/alfredo.tres`: a second rule at `keepers_house` on the lighthouse key, after his lot rule (D12)
- [x] 2.6 `NpcTalk.talk` returns `offered` and `NpcKeeper` reports it to `favour_asked`, so a first favour's offer lays (D13)

## 3. The beam

- [x] 3.1 `EstrechoTuning` beam fields and values; `EstrechoPass.strait_route(route, estrecho, lit)`; `Crossing.enter_strait` reads the flag (`lamp_lit`); `opening_line(..., lit)` and the crossing HUD (D9)
- [x] 3.2 `FaroBeamView` on a lit Strait, and its glints in `NightDarkness.sea_glints` (D9)

## 4. Tests

- [x] 4.1 `test_la_farera.gd`: data, the talk's order (offer, pay, letter asked in turn, never first), the drums' lay, the medal's condition, `strait_route` and the opening with and without the lamp, the five endings' pages
- [x] 4.2 `test_la_farera_choices.gd`: choices in a talk (a stale ask, out of reach, a forged choice, a dead companion's condition, the local ask, a second ask, a trader keeps its panel, at most three in order), another voice, NPC_IN_PARTY (the pick and the close, and the reward with conditions both ways, are in 4.3)
- [x] 4.3 `test_la_farera_solo.gd` (1 player, offline, through the shell on a journey whose second island is the lighthouse key): meet her in the house, the drums laid and fetched, the lamp, the medal as a *Maestro*, the letter, Alfredo's choice, the final crossing's drift halved, her line in *Solo*
- [x] 4.4 `test_la_farera_net.gd`: the drums at the same spots on the client, a client's pick checked and applied by the host (the host's own player refused, a stale pick, once), the flags on the client, a real final crossing from the lit key halved on both peers with the beam on the client

## 5. Docs and checks

- [x] 5.1 docs/CHARACTERS.md (what was decided for Caridad), TASKS.md
- [x] 5.2 Import twice clean, smoke 0 problems, the related tests, `test_run_bot` 6/6, the art tool tests, the full suite
