# Proposal: la-farera

## Why

Caridad, la del faro, is one of the three NPCs whose quests lead to the endings (docs/CHARACTERS.md, "La Vieja Caridad"; TASKS.md "Ramón, Caridad, Rodríguez quests and ending flags"). The lighthouse key is now an island (el-faro: chain `lighthouse_caridad`, the keeper's house `keepers_house`, the dock, the well and the tower), the endings read run flags (los-finales: an NPC never met fills a role when its conditions hold, the `caridad_lamp` case), and a standing NPC's favours are paid by hand, asked in turn and can lay what they ask for (la-foto, las-nasas). What is missing is Caridad herself: the woman in the keeper's house, her lamp, her letter, and the ways they reach the last crossing and the endings. Her letter's design also asks for something the game cannot do yet: a choice in a talk ("Whether you tell her is a choice; both answers are written").

## What Changes

- **Caridad stands in the keeper's house** on the lighthouse key (`npcs/caridad.tres`, a rule on chain `lighthouse_caridad` at the POI `keepers_house`, every time the party lands there). Her own look (an old woman in the naval academy's faded navy, grey-white hair in a bun: a new hair part, own work), her talk in a teacher's formal Spanish (`dialogue/caridad_talk.tres`: greeting, chat, the favours, a greeting for a Maestro), a libreta line on the first meeting, and her voice rules: never swears, says *¡Mira que tú eres bruto!* with love, quotes Martí (real words only) and says Martí left too.
- **El queroseno** (her first favour, offered at the first talk): two drums of *luz brillante* (`bidon` ×2). Asked, she lays the two drums the supply launch lost, in the shallows within reach of her house (the las-nasas lay), so every run that lands on the key can light the lamp, and a party that already carries a drum may hand that one in. Paid, she lights the lamp: the run flag `caridad_lamp`. With a *Maestro* standing in the party when she is paid, she also gives the *Medalla de la Caridad* (UNLOCK_KEEPSAKE: every player's profile opens it at the run's end). A favour's reward with conditions is now paid only when they hold.
- **The beam on the last crossing.** While `caridad_lamp` holds, the final crossing (the Strait) shows her beam sweeping from the south, glinting through a night crossing like the cutter's searchlight, and it holds the course: the Gulf Stream's push on the vessel is halved (`EstrechoTuning.beam_current_factor`), because a light at your back is a bearing against the current. The opening gets one more page that says so.
- **Her place in every ending.** A credits role in all five ending scenes, filled while `caridad_lamp` holds whether or not the party met her this run (the los-finales rule for an NPC never met), with her own line in each scene, and a line for the letter in the scenes it reaches.
- **La carta** (asked in turn once the lamp is lit): she asks the party to carry a letter to her brother Octavio in Hialeah (a fictional name). Taken, it is an item the taker holds (`carta_de_caridad`: light, never island loot, kept overboard, no use) and the flag `caridad_carta`. Her brother died in 2003. With Doctor Alfredo in the party (he lived 25 years in Hialeah), Alfredo whispers it, and a choice opens: tell her or not. Both answers are written (`caridad_verdad`, `caridad_callado`), the letter goes with the party either way, and the endings read which.
- **Alfredo at the house:** Doctor Alfredo also stands at the keeper's house when the party comes before he joined (his character sheet's place), so the choice can be met; the companion lot is unchanged.
- **Choices in a talk** (generic): a dialogue state may end with 1-3 choices (the data already has them: `DialogueStateData.choices`); when a talk with a standing NPC runs to its last line and that line's state has choices that hold for the player, a small choice panel opens; the pick is an ask the host checks, applies (the choice's effects) and answers with the choice's next lines. Closing it picks nothing.
- **Another voice in a talk** (generic): a talk line whose speaker is another NPC shows that NPC's name and portrait (Alfredo's whisper in Caridad's talk).
- **A companion with the party** (generic): the condition "NPC in party" is interpreted: the companion joined, is alive and is with the party on this island.
- **A first favour's offer lays** (fix): what a favour lays now goes down when the first favour is offered at the first meeting too, not only when a later favour is asked in turn.
- **Docs:** CHARACTERS.md (what was decided), TASKS.md.

Out of scope here, each its own later change: *La lección* (finding Polaris on three nights, the charts and Navigation +2: `la-leccion`) and Rodríguez's *El trato del capitán* (the letter at the capture: `el-trato`).

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `npcs-dialogue`: Caridad at the keeper's house, Alfredo at the house, *El queroseno* and its drums, *La carta*, telling her with Alfredo along; choices in a talk, another voice in a talk, a companion with the party, a reward with conditions.
- `crossing`: the beam on the final crossing while the lamp is lit, halving the Gulf Stream's push, and its opening page.
- `endings-progression`: Caridad's credits line in every ending while the lamp is lit, and the letter's line.

## Impact

- Data: `npcs/caridad.tres` (spawn rule, lays, favours, ending roles), `npcs/alfredo.tres` (a rule at the keeper's house), `dialogue/caridad_talk.tres`, `dialogue/caridad_libreta.tres`, `items/carta_de_caridad.tres` (+ icon), `estrecho_tuning.tres` (`beam_current_factor`, the beam's page and drawing numbers), `scenes/npc/looks/caridad.tres`, `hud_text.tres` (the choice panel's words).
- Code: `NpcKeeper._pay` (reward conditions), `NpcTalk.talk` (`offered`, the favour whose offer plays), `ConditionCheck` (NPC_IN_PARTY), `NpcTalkPanel` (a line's own speaker), a choice role and panel beside the trade's (`NpcChoices`, `ChoicePanel`), `EstrechoPass.strait_route` and `Crossing.enter_strait` (the lamp), `EstrechoTuning.opening_line`, a beam view on the crossing and its glints in `NightDarkness.sea_glints`.
- Art: Caridad's hair part (tools/art/companions.json), the letter's icon (tools/art/item_icons.json), the beam (drawn in code).
- Tests: `test_la_farera.gd`, `test_la_farera_choices.gd`, `test_la_farera_solo.gd` (1 player, offline, a journey whose second island is the lighthouse key), `test_la_farera_net.gd`.
- Depends on el-faro (on main since #235) and las-nasas (favours asked in turn, the lay: #234, merged).
