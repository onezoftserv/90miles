# 90 Millas — Session Handoff

Paste this file, or point Claude Code at it, to start a coding session. It says what the project is, what exists, what to do first, and how to work.

Shortcut: `START.md` holds the exact prompt to paste.

## 1. What you are building

A 1–4 player co-op survival roguelite in Godot 4 (GDScript). Cuban balseros island-hop across the Florida Straits. Each island is a level cleared by finding an escape route; a scrolling-sea crossing links islands; sharks, weather and the guardacostas are the threats; rescued NPCs change the ending. Hard from run 1; dying carries over half of the skill practice and the recipes and plants learned (NPC trust is not carried yet), and eases the world slightly (capped). Spanish first, Cuban slang, political satire, swearing.

Read in this order: `CLAUDE.md` → `docs/GAME_DESIGN.md` → `openspec/project.md` → `TASKS.md`. Open `docs/CHARACTERS.md`, `docs/BESTIARY.md`, `docs/ISLANDS.md` when a task touches those.

## 2. What exists today

| Path | State |
| --- | --- |
| `docs/*.md` | Complete design: game, characters (30 NPCs), bestiary (44), islands (18 layouts, 23 set pieces), items (159), content manifest (~400 resources), assets |
| `openspec/project.md` + `openspec/specs/*/spec.md` | 26 capability specs with requirements and scenarios |
| `CLAUDE.md` | Conventions and don'ts |
| `TASKS.md`, `tasks/` | Ordered task list: sections 0 to 11 for v1, then v1.5, v2, the iPhone and v3; the newest entries wait in `tasks/` |
| `tools/fetch_assets.py`, `tools/clone_references.sh` | Asset and reference download scripts |
| `.gitignore` | Ignores `reference/`, downloaded assets, secrets |
| `game/` | The v1 game: code, data, art, sound and tests |
| `backend/` | Empty until v3 |

## 3. The first session (done, kept as a record)

All four steps are done. A new laptop still needs step 1 and the fetch of step 2, from the repo root.

1. **Tooling** (TASKS §0)
   - Confirm Godot 4.7.2 is installed; note its path.
   - In Claude Code: `/plugin marketplace add https://github.com/affaan-m/ECC` and `/plugin install ecc@ecc`. Copy rules: `git clone https://github.com/affaan-m/ECC.git /tmp/ecc && mkdir -p ~/.claude/rules/ecc && cp -R /tmp/ecc/rules/common ~/.claude/rules/ecc/`.
   - `npm install -g @fission-ai/openspec && openspec init` → choose Claude Code. Keep the existing `openspec/` files when it asks.
   - Godot MCP: `git clone https://github.com/Coding-Solo/godot-mcp.git ~/tools/godot-mcp && cd ~/tools/godot-mcp && npm install && npm run build`, then `claude mcp add godot -e GODOT_PATH=<path> -- node ~/tools/godot-mcp/build/index.js`. Restart Claude Code. Verify with `claude mcp list`.
   - AWS and GitHub MCPs (README §5). Verify both respond.
   - The repo already exists on GitHub (`onezoftserv/90miles`): clone it rather than running `git init`.
   - `./tools/clone_references.sh` → `reference/` (git-ignored).
2. **Assets** (TASKS §1): `python -I tools/fetch_assets.py`, then the manual downloads in `docs/ASSETS.md`. Write `game/assets/CREDITS.md`.
3. **Skeleton** (TASKS §2): `/opsx:propose project-skeleton`, review, `/opsx:apply`. Run the project through the Godot MCP; it must open and quit clean. `/opsx:archive`.
4. **Milestone A** (TASKS §3): one spec at a time, in the listed order, each as its own OpenSpec change. Stop at the playtest and report drain numbers.

## 4. How to work

- **One capability per change.** `/opsx:propose <spec-name>` → edit the proposal so its tasks match the spec's requirements → `/opsx:apply` → run via Godot MCP → tests → `/opsx:archive` → commit.
- **Specs are the contract.** If a requirement is wrong, change the spec in the proposal first, then the code. Never silently diverge.
- **Run after every change.** Use the Godot MCP to launch and read the debug output. GUT tests for anything pure (generation, meters, recipes).
- **Data, not code.** New creatures, items, NPCs, recipes and chains are `.tres` resources. If adding one needs a script edit, the design is wrong.
- **Host authority.** Every gameplay state lives on the host. Clients send intents.
- **Reference games are read-only.** Study the files listed in `reference/README.md`, then write GDScript from scratch. Never paste from them.
- **Writing.** Spanish first. Handwritten lines in `game/resources/dialogue/`. AI lines from `backend/`, with fallbacks, are v3. No invented quotes attributed to real politicians.
- **Keep the task list current** through `tasks/<change>.md` files, one per pull request (`tasks/README.md`), not by editing `TASKS.md`.

## 5. Decisions already made (don't reopen; a dated number is of its day, and where the game has moved on since, the standing spec is right)

- Engine Godot 4, GDScript, 2D top-down pixel art, 16×16 tiles, 640×360
- Real-time (not turn-based), host-and-join co-op, 1–4 players
- v1 scope (owner, 2026-11-08; AI and voices moved from v2 to v3 on 2026-12-22): challenges, seeded and daily runs, and Steam joining are v2; AI dialogue, voice acting and runtime TTS are v3. v1 keeps music, the profanity toggle, the English translation pass and the six set pieces, and ships handwritten lines only (TASKS.md "v2" and "v3").
- Order of the releases (owner, 2026-12-22): v1 on Windows, 1.5 on Android, v2, then the iPhone. Work for the phone never changes how the Windows game looks or plays, and what the two would share waits until v1 is out (TASKS.md "v1.5").
- Player looks (2026-11-08): the background sets the outfit and one signature item drawn on the body; the player picks man or woman, skin, hair and clothing colour in the lobby; extra hairs, hats and outfits unlock when found in a run, remembered per install (`player-looks`, after `art-pass`).
- Movement sync: host authority with client prediction and reconciliation, driven by `MoveIntent` (2026-11-05)
- Heat rises 0 → 100 with sunstroke at 100; meter drains get retuned in `survival-meters` so thirst empties in about 1–1.5 in-game days (2026-11-05)
- Art direction C, "GBA tropic" (2026-11-08; replaces "characters are 16×16 on Kenney CC0 bases" from 2026-11-05): a bright *A Link to the Past* / Pokémon look, 1 px dark outlines, 3/4 view, 16×16 tiles, players about 16×28 in 32×32 frames anchored bottom-centre on a one-tile footprint; MetroCity, Zelda-like (ArMM1998), Scallywag, Eldiran, DawnLike, Tiny, Tiny Heroes – Animals, Kyrise and Shikashi were downloaded with permission; missing pieces are kitbashed from them by hand to one master palette, rough first; only used files are copied into tracked folders with their `License.txt`; CC-BY credits in `game/assets/CREDITS.md` and an in-game credits screen; `tools/fetch_assets.py` learns every pack (OpenSpec change `art-pass`)
- The seven provisional `player-movement` choices (crawl 1 tile/s, free treading, drag on press, per-interactable holds, 16×16 placeholder (superseded by art direction C, 2026-11-08), 1 tile/s east current, dives need >10 energy) are confirmed (2026-11-05)
- Solo is first-class (every feature works and is winnable with 1 player); the solo-play rules and their six details (3 s self-climb, island 1 capture restarts island 1, final-crossing capture goes straight to Devuelto, crocodile deep-water death roll 20 + bleeding, "starting item" means anything a player starts with, 1 tile/s drift with nobody aboard) are confirmed (2026-11-05)
- survival-meters numbers confirmed: 1 in-game hour = 30 s (dawn 06:00), thirst 6/min, hunger 3/min, heat ±45/min in the 10:00–16:00 sun, a lit fire within 5 tiles stops the alone-at-night morale drain; only fresh-water cups revive (2026-11-05)
- coop-networking choices confirmed: one live level per session in v1, Windows + Linux desktop, snapping corrections; reconnects reclaim the body via a stable player id; solo runs stay closed to joiners and hide the quick-chat wheel (2026-11-05)
- weather-daynight numbers confirmed: calm 3 : squall 1 roll weights (about one squall a day, any phase, no extra heat), phase and squall tints with a 20 s blend, a 10 s co-op resync, a 6 px horizon line, the squall warned at its roll, and a run starting at 06:00 dawn; clients run the clock between resyncs with rolls off (2026-11-06)
- crafting-inventory choices confirmed: a coconut needs a blade (1 knife use), gives 1 serving and counts as a meal (+10 energy); the rain catcher is 1 tarp + 4 driftwood and fills from its recipe's squall; the workbench is a placed station, fire and rain catcher are build sites; fire takes 30 s by friction and needs tinder; revive is a per-item use on a downed or last-stand teammate; effects apply when the host receives the use; the stack, weight, fire (360 s), rain (30 s) and rate (10/s) numbers stand (2026-11-06)
- sandbar-island choices confirmed: 8 driftwood (2 hut, 6 beach, refreshed after a squall), 3 dry grass, 10 coconuts over 6 palms, a 2 s palm climb for 5 energy, a 64×40 crescent with a 4×3 hut and the solo spawn 3 tiles from it, fixed co-op spawns 10–20 tiles apart, tide pools always present until tides exist, the new items' stacks and weights (2026-11-06)
- escape-routes choices confirmed: the sandbar holds 3 rope (flotsam 1, hut 2) so the raft is buildable on day 1; raft work 60 s for any party size (at least one worker, Mecánico 2× later); everyone qualifying within 5 tiles boards automatically ("me quedo" later); one pair of binoculars (the starter's) lets the group swim, but none are placed on the sandbar; a launched raft leaves a fresh empty site; a 1 s launch hold (2026-11-06)
- sandbar-size confirmed: the sandbar is about 3× bigger, an 80×72 open crescent opening east with 991 land tiles and a ~90-tile arc (~22 s walk); co-op spawns are chained 20–30 tiles from the next in join order (not every pair: that needs a C round a lagoon), solo spawn by the hut; same POI counts (2026-11-08)
- crossing choices confirmed: a squall throws every rider who is not tied down into the water (1 s tie-down during the 60 s warning); swimmers drain energy every second and drown at −10 health/s at 0 energy, the swim route at 0.4×; falling in costs 10 energy; raft crossings 60–90 s, swims 60 s; coast shark pass 0.5 and rocks 0.25, at most one each; no steering yet (coast drift 0); rescue reach 1 tile (2026-11-08)
- coast-cay confirmed (2026-11-08): riders whose crossing ends wait out of play on the shore with frozen meters; when no living player is left on the sandbar and no crossing runs, the host loads the coast cay for every peer (one live level), riders land within 5 tiles with the health and energy they had, an intact raft is beached at the raft site and can be launched again, a solo player never waits; the island-generation requirement is named `Any handmade layout builds the island` (secret-cay drops its copy); the lagoon's brackish water is unlimited
- creatures-ai choices confirmed: gulls take one food from a player's first food slot on land and are back at their palm after 30 s; one reef shark offshore round the sandbar (≥ 2 tiles from shore) strikes only a bleeding swimmer or one below 20 energy (100 → 75); crabs come out at night, 6 per beach, halved by a lit fire, ×1.2 per extra player (6/7/8/10); a shoo is an interact within 2 tiles; shark health 60 and the other speeds as in the .tres files (2026-11-08)
- crossing-late-join choices confirmed: a joiner hides riders whose crossing already ended (as on the host); riders appear where the host has them, not at their deck spot; the joiner's crossing clock starts at the host's elapsed time and nothing that already happened replays (2026-11-08)
- coast-cay choices confirmed: riders who arrive first wait out of play with meters frozen until nobody living is left on the island and no crossing runs, then everyone lands within 5 tiles with their crossing health and energy and an intact raft is beached for reuse (solo never waits); a waiting rider is no living teammate, so the last player left gets the solo last stand; the lagoon's brackish water is unlimited (thirst +10, then −5 after 30 s); no spectate camera yet, the rope cache visible until skills exist, no noni, no workbench on the cay, the sturdiest intact raft beached; the sign lines are draft Spanish for the voice pass (2026-11-08)
- crossing-shark-sync confirmed: every peer, and a late joiner, sees the crossing's reef shark (spawned through the session's entity spawner, timed by the host, not one of the island's creatures) (2026-11-08)
- status-sync confirmed: a player's statuses are synced to every peer like the meters, and a red "Sangrando" tag shows under the local player's meter bars while they bleed ("Sync and show a tag") (2026-11-08)
- run-end choices confirmed: co-op summaries offer only "Volver al inicio" (a client keeps its summary if the host leaves), solo gets "Otra vez"; a creature kill records the creature's id, hunger/heat/energy/morale are not causes, a downed death keeps the cause that downed the player, a removed player who already died keeps that cause, the fallback is `other`; the one-liner is (run_seed + n) mod count from a host run seed; full lines until the profanity toggle, soft variants written; "Días" counts from 1; the summary panel, its strings and buttons, a randi() run seed rolled at each run start and the PanelLabel theme stand as built; the 20 lines stay drafts for the voice pass (2026-11-08)
- ui-shell choices confirmed at its archive: windowed at the largest whole-number scale, Pixelify Sans and Press Start 2P, the Kenney palette, "Balsero", the title line; a dead co-op player will spectate a living teammate (Milestone G), the camera stays on their body until then (2026-11-08)
- coop-reconnect choices confirmed at its archive: a failed claim joins as a new player, the secret travels in plain text over ENet, a reclaimed body keeps its first node name, a 10 s join timeout (2026-11-08)
- inventory-hud merged (#35) and archived after ui-shell and coop-reconnect (2026-11-08)
- island-generator built (2026-11-25, PR #128): a generated island is named by its chain id, its island index and its hash in the travel message and the world state; a client whose hash differs warns and takes the host's canonical text once; cosmetic variants key on the island hash; the lee coast is the cells whose ray west reaches open water (a narrower rule than "any of W, NW, SW", which left no rock for the traps; awaiting the owner's OK)
- island-generator choices confirmed (spec only; the build waits for the Milestone A/B playtest): the first generated chain is the reef cay, traps variant (`reef_traps`), reached from a dev scene and tests until run structure exists; 96×64 with 1,000–1,300 land cells, every land cell within 10 tiles of water, the farthest 9–22 s from the landing; 50 tries (the last 5 without rolled POIs), then the chain's seeded fallback; a client whose island hash differs warns and takes the host's layout; driftwood ×0.8 per extra player, never below a raft (8/6/6/6); a cave seep with 2 rain cups refilled each dawn and a 3-palm, 5-coconut grove on about half the reefs; integer-only landmass steps; the generator emits an in-memory IslandLayoutData (2026-11-08). Re-checked against main on 2026-11-14 with none reopened; the reef has no workbench, so no fire or rain catcher, as on the coast cay; the build still waits for the playtest (2026-11-14)
- Multiple endings by who you saved; secret ending if Yunior lives
- AI dialogue (v3): Claude Haiku 4.5 on Bedrock for important NPCs and recurring texts only; Nova Micro as cheap fallback
- Voice (v3): Chatterbox clones for handwritten lines; Kokoro runtime TTS is a stretch goal
- Difficulty: brutal on run 1; Experiencia carry-over (50% of the skill practice on death, 100% on a landing, never past level 2; trust is not carried yet) plus capped world easing (8 levels max)
- No faith/religion meter (the medal's revive, the Virgencita's Ánimo and the promise at her niche are in the game)
- Reference games are GPL (Brogue CE: AGPL-3.0) and are never copied

## 6. Open questions to settle during the first playtest

- Day length 12 minutes and the §4 drain numbers are first guesses; tune so 2 players survive about 3 days on the sandbar with effort.
- Does the patrol loop at 3:00 feel fair on island 1? If not, start at 3:30 and let Experiencia shorten the gap instead.
- Haiku's Cuban Spanish (v3): test 50 contexts before building the NPC UI around it.

## 7. Session end checklist

- [ ] Project runs clean through the Godot MCP
- [ ] Tests pass (`godot --headless --path game -s res://tests/smoke.gd`, then GUT; see CLAUDE.md Testing)
- [ ] OpenSpec change archived or left clearly in progress in `openspec/changes/`
- [ ] The task list updated: a `tasks/<change>.md` entry (`tasks/README.md`)
- [ ] Commit with a conventional message; push
- [ ] Note any spec you changed in the commit body
