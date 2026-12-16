## Why

`docs/ISLANDS.md` lists "Someone else's signal fire" as set piece 4 ("Any": "A fire on the far point already drawing a patrol") and describes it in §"Set pieces": "a fire on the far point is already drawing a patrol. Put it out or use the distraction." No island has ever lit one. The game already has every part it needs: a lit fire is smoke that a patrol boat in sight answers by docking and landing its squad, which searches every lit fire first; the informer's call brings the patrol to an island sooner; and the launch is seen by day only through `LaunchSight`. This change builds the set piece from those parts, so the patrol's smoke rule becomes something the party can turn either way.

## What Changes

- **The set piece** (`set_pieces/others_fire.tres`, "La humareda"):
  - It stands on the islands whose family has a patrol that lands squads: the sandbar, the coast cay, the mangrove, the reef and the rocky key (`chain_families` [0, 1, 2, 3, 4]), from island 2. Read against the island's own family (`IslandLayoutData.chain_family`), so the drawn coast cay holds it too. Never off the graph.
  - It stands on 20% of those stays, on dice of its own and never at run seed 0. Once its fire has been lit in a run, no later island lights it (the host reads the run flag at the moment).
- **The fire** (keeper `Humareda`, a session child on every peer):
  - At a moment on its own dice, 30 to 90 s after the island is furnished, counted only while a player is on the island, the host lights it: an ordinary fire (the `fire` recipe's structure, spawned lit on every peer) that burns 420 s.
  - It stands on the far point: the land cell where a fire may stand (no water, no roots, no sand the tide takes, no structure on it) within 2 tiles of the open sea and under no roof, so its smoke draws a boat in sight at any hour, and farthest from every player on the island and from the raft site.
  - Every player on the island reads where the smoke rose, by the compass point from their own place: «¡Humo pa'l norte! Alguien prendió una candela en la punta y eso trae a la guardia.»
- **It draws the patrol.** A boat in sight answers its smoke by the smoke rule as it stands (it docks and lands its squad, who search the lit fires first). If the fire still burns 45 s after it was lit and no boat has docked for it, the patrol is brought sooner by the informer's means (`InformerKeeper.hurry`): the boats that are away come to their horizon now, and an island whose patrol roll left it no boat gets the boats its patrol rule names.
- **Put it out.** The fire is put out with the fire's own hold (2 s), as any fire. Put out before any boat docked for it, every player on the island reads «La candela de la punta se apagó antes de que la vieran.», and no squad comes for it.
- **Use the distraction.** While the squad of a boat that docked for this fire is out (rowing in, searching, rowing out), the guard watches the point and not the sea: no boat of the island sees a launch more than 12 tiles from the fire (`LaunchSight`). The launch prompt, the objective row and the stay clock read the same rule. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie mira el mar.») and when it ends («La guardia volvió a la lancha: ya miran el mar otra vez.»). The soldiers ashore still see and chase whoever they find. A fire still burning when the squad has gone draws the boat again on its next lap, as any fire does.
- **Patrol:** `PatrolRoute` remembers the point it docked for (`dock_point_px`, beside the cause it already keeps), so the keeper can tell a squad out for this fire from one out for anything else.
- **Every peer** knows where the fire stands, whether the guard is busy with it and whether it went out unseen: the host tells each client as it happens, and a joiner or a player back in the run after its join state, with no line.
- **Solo:** the lone player meets it, puts it out alone or launches alone while the squad searches the point. Nothing needs a teammate.
- **The run bot** is not taught the piece: it launches whenever `LaunchSight` lets it, so it takes the window when its raft is ready. Its tree is paused, so it steps the keeper and burns the keeper's fire down by hand, as it does the drone and the contest. The bands are measured with the piece rolling as shipped.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Someone else's signal fire".
- `guardacostas-stealth`: ADDED "The guard busy at someone else's fire".
- `coop-networking`: ADDED "Someone else's fire on every peer".
- `content-data`: ADDED "The signal fire's data"; MODIFIED "A set piece's place filters" (a piece may be read by the island's own family).

## Impact

- **Code:**
  - new `scripts/world/humareda.gd` (the keeper: the roll, the moment, the far point, the fire, the draw, the window, the lines, the joiner) and `scripts/world/humareda_tuning.gd`;
  - `scenes/levels/sandbar_island.gd` furnishes it after the creatures;
  - `scripts/stealth/launch_sight.gd` asks the keeper (by node name, no class named: the load cycle) before any boat;
  - `scripts/ai/patrol_route.gd` keeps the point it docked for;
  - `scripts/levels/set_piece_sites.gd` gains `fits_family`;
  - `tests/helpers/run_bot.gd` steps the keeper and its fire (the bot's tree is paused).
- **Data:** `resources/set_pieces/others_fire.tres`, `resources/humareda_tuning.tres`, seven lines in `resources/hud_text.tres`.
- **Docs:** `ISLANDS.md` (the set piece row and §"Set pieces"), `CONTENT_MANIFEST.md`, `TASKS.md`.
- **Tests:**
  - `test_la_humareda.gd` (data, roll rate, families, once a run, the far point, the moment, the draw, the window, the lines, nothing moved);
  - `test_la_humareda_solo.gd` (1 player, offline, through the shell: put out unseen; the launch in the window);
  - `test_la_humareda_net.gd` (host and client, and a joiner).
- **Balance:** a squad comes to the island on about half the runs, once, unless the party puts the fire out; the window gives a day launch while the squad searches. The bands are measured, main against this.
