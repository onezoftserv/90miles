# Proposal: los-gemelos

## Why

`docs/ISLANDS.md` "Chain variants" gives the sandbar a second face: **the twin bars**, two bars with a channel between them, stingrays in the channel, and players who may start on different bars. Today every run starts on the crescent. Island 1 is the one island every run sees, so it is the start that most needs a second face. `el-caserio` built what a hand-drawn island needs to be drawn whole in another shape, and the stingray (`raya`), a creature glyph on a hand-drawn layout, split co-op starts and the tide's band all exist. What is missing is the drawing itself.

## What Changes

- **Los bancos gemelos.** The sandbar lists the variant `gemelos` with weight 0.5 against the standard's 1.0, so about one run in three starts there. The variant is drawn whole, `el-caserio`'s way, with what the crescent holds split across two bars:
  - **The north bar** has the ruined hut (its shade, the bench, the tarp, the knife, 2 rope and 2 driftwood), the first sign, palms, and the solo start.
  - **The south bar** has the flotsam (2 inner tubes, 3 plastic jugs and a rope), the tide pools, palms and the raft site.
  - **Driftwood and dry grass** lie on both bars.
- **The channel.** Shallows 4 to 6 cells wide run between the bars, open to the sea at both ends. At one place, the ford, the channel narrows to 2 cells between beaches. The low tide's band (one cell from each beach) uncovers the ford, so for the half of every day that the tide is out the bars join by a dry walk. Elsewhere, and at the ford at high tide, crossing means swimming.
- **Stingrays in the channel.** Four stingrays lie buried in the channel, posted by the layout's own creature glyph. Each is at least 2 cells from any beach, so the low tide never uncovers it, and none is near the ford. Crouching (to shuffle) or sandals stop a sting, as on a reef.
- **A sign at the ford** tells it: dry at low tide, rays at high tide.
- **A fix the channel needs: hazards in the shallows.** No hazard standing in the shallows could touch a real player: everyone in the shallows swims, and a swimmer passed over every hazard, so the reef's urchins and stingrays never stung anyone and crouching could not shuffle (a crouch in the water is a dive). In the shallows the feet now reach the bottom: a swimmer there wades onto a hazard, and holding crouch there (a dive, or a swim with crouch still held) is the stingray's shuffle. Only a swimmer in deeper water passes over.
- **Different starts.** The co-op starts 1 and 3 are on the north bar, and 2 and 4 on the south bar. A duo starts one on each bar, three players two and one, four players two and two. A solo player starts by the hut and crosses at least once, since the tubes and the raft site are on the south bar.
- **The same island otherwise:** the crescent's routes (the raft, the binoculars swim, Ramón's boat at 0.3), its parajes rules, its sign and its counts of food, water, wood, tubes and rope.
- **Name and landing line:** the island is named "Los bancos gemelos" ("The twin bars") with its own description, and each player says one line when the run starts there.
- **Tests start on the crescent.** Island 1 is where every shell test starts. The GUT pre-run hook pins the sandbar's standard before each script and after each test, so which tests stand on the twin bars never hangs on the dice of whatever seed a test rolls. A test that wants the twin bars pins them in its `before_each`.
- **The run bot and the bands.** The careful, veteran, novice and four-player lanes are measured with the twin bars pinned against the crescent.
- **Left for later:** a third layout for island 1, and any rule that moves a stingray back after the tide has moved it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: the twin bars (their layout, contents, channel, ford, stingrays, starts, routes and draw).
- `ui-shell`: the twin bars' name, description and landing line.
- `creatures-ai`: hazards in the shallows touch a swimmer there, and a crouch held in the water is the shuffle.

## Impact

- New: `resources/islands/variants/sandbar_gemelos.tres` (outside the catalog's folder, reached only through the sandbar's variant); tests `test_los_gemelos.gd`, `test_los_gemelos_bajo.gd`, `test_los_gemelos_solo.gd`, `test_los_gemelos_net.gd`.
- Changed: `scripts/ai/static_hazard.gd` (hazards in the shallows), `resources/islands/sandbar.tres` (the variant), `tests/hooks/pre_run.gd` (tests start on the crescent), `docs/ISLANDS.md`, `TASKS.md`; the run bot only if the bands ask for a rule.
- The standard sandbar is unchanged: on every run seed that draws it, its text and island hash are as before; a test pins this.
- Networking: nothing new is sent. The variant is in the dressed island's text every peer reads, and the stingrays, starts, tide and pick-ups use the island's existing sync.
- Difficulty: the shallows fix makes every reef's urchins and stingrays real; the reef path's win rates before and after are measured.
- Difficulty: the same food, water and raft parts as the crescent, with a crossing between them and four buried stingrays (10 health a sting); its bands are measured against the crescent.
