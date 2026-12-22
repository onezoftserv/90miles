# 90 Millas — Free Assets

Every asset source is free for commercial use and for redistribution of the raw files in this public repository. Downloaded packs are git-ignored (`game/assets/kenney/`, `game/assets/oga/`, `game/assets/itch/`, `game/assets/audio/ambience/`) and keep their own license file next to them. Only the files the game actually uses are copied into tracked folders under `game/assets/art/<area>/`, each with its `License.txt`, and no tracked scene, resource, GDScript or shader under `game/` may refer to a git-ignored folder (`CREDITS.md` and the pipeline tools in `tools/` name those folders on purpose).

`tools/fetch_assets.py` downloads the packs marked **auto** and the OpenGameArt art packs below; for the rest, whose site requires a login or a click, it prints the page and the target folder (see Pipeline).

## Art direction (decided 2026-11-08)

Direction C, **"GBA tropic"**: a bright *A Link to the Past* / Pokémon look with saturated colours, 1 px dark outlines and 2–3 tone shading, in a 3/4 view. Tiles are 16×16. Players are about 14×29 figures (chibi, about 2 heads tall) in 32×32 frames, anchored bottom-centre on a one-tile (16 px) footprint, with the head about one tile into the row above; collision stays a small circle at the feet. This replaces the 2026-11-05 decision of 16×16 characters on Kenney bases. Pieces no pack has (the climbable palm with coconuts and gull nests, the raft and its damage states, coconut, inner tube, plastic jug, tarp and other island item icons, the Cuban cast's extra poses such as crouch, swim, downed, drag and carry, mangroves, sea grapes, a thatched bohío and palm-frond lean-to, portraits) are made by editing and kitbashing the CC0 and CC-BY pack pieces by hand to one shared master palette, rough first and refinable. The first pass is the OpenSpec change `art-pass`.

**How a picture must look (sizes, light, outlines, colours) is in [ART_RULES.md](ART_RULES.md)** since the full pass of 2026-12-22. The ground and the sea are own work since then (`la-isla-de-nuevo`): `tools/art/ground.py` paints them and `tools/art/terrain.py` builds the sheets, with no pack.

## Downloaded art packs (2026-11-08, with the owner's permission)

| Pack | Author | License | Folder | Used for | Measured |
| --- | --- | --- | --- | --- | --- |
| MetroCity Free Top Down Character Pack 1.0 and 2.0 | JIK-A-4 | CC0 | `itch/metrocity/` | players (and later NPCs) | 32×32 frames; one body in 6 skin tones; a 6-frame cycle in 4 facings (left = mirrored right) that bobs 1 px (side view lifts 2–3 px); hair, outfit (4–12 colours) and suit layers on the same grid; a 12×7 shadow; figure about 14×29 with a light skin-and-grey edge, not a dark outline |
| Zelda-like tilesets and sprites | ArMM1998 | CC0 | `oga/zelda-like/` | land tiles, logs, rocks, props | 16×16 tiles (`Overworld.png` 40×36); grass and sand edges onto water as a 2×2 island and a 3×3 pond, with their own water strip and foam rim (13 of 16 corner tiles: no islet, no diagonals); baked half-transparent prop shadows; hero 16×32 cells, figure about 15×20 |
| Scallywag – Water and Islands | Foozle / Pixel Carvel | CC0 | `itch/scallywag-water-islands/` | sea texture, palm fronds, floating debris | 16 px grid, straight-down view, 3-frame deep water, foam rims |
| Scallywag – Ships | Foozle / Pixel Carvel | CC0 | `itch/scallywag-ships/` | later: wreck and route-map references | 720×672 sheet |
| 16×16 Shoreline Wave Animation Tiles | Eldiran | CC0 | `oga/eldiran-shoreline/` | animated foam on shores | 4-colour template (plus black label text), a mid-tile shoreline: 8-frame edge and 8-frame curve (16×33, two tiles) |
| DawnLike 16×16 Universal Rogue-like tileset v1.81 | DragonDePlatino, palette by DawnBringer | CC BY 4.0 | `oga/dawnlike/` | shark and fin, items (rope, dagger, glasses, fruit), Platino (hidden on the hidden cay's chest ledge), later creatures | 16×16, 2 frames per creature, DawnBringer's 16-colour palette (DB16; none of its colours is in DB32, so it is remapped like the other packs); no crab |
| Tiny, Tiny Heroes – Animals | Kacper Woźniak (thkaspar) | CC BY 4.0 | `itch/tth-animals/` | the seagull (later the galleguito, snakes) | 16×16; gull in 3 facings, 4 standing and 4 flying frames |
| Kyrise's Free 16x16 RPG Icon Pack v1.3 | Kyrise | CC BY 4.0 | `itch/kyrise-icons/` | item icons (wood, cup, bottles, fish, fruit) | 350 icons at 16×16, black outlines, 111 colours |
| Shikashi's Fantasy Icons Pack v2 | Matt Firth (shikashipx); game-icons.net bases | CC BY 4.0 (game-icons.net CC BY 3.0) | `itch/shikashi-icons/` | later: HUD meter and status icons after a palette reduction | 245 icons at 32×32, 1,237 colours |

The installed Kenney packs (all CC0) may fill gaps, but their flat or outline-free styles must pass the same palette and outline rules. DawnLike's own README asks users to hide its "Platino" sprite somewhere in the game; that is a request, not a licence term.

**What `art-pass` uses (final, 2026-11-13).** Tracked copies, each listed in `game/assets/CREDITS.md` and its folder's `License.txt`:

- MetroCity: the player body, hair and outfit parts (`characters/parts/`) and the 12×7 drop shadow (`shadows/`).
- Zelda-like: the coast's outline (the sand and dune shapes in `terrain/`, the foam's in `sea/foam.png` and the shade decal's in `decals/`; the ground inside them is own work since 2026-12-22); the barrel, bench, sign board and log of the rain catcher, workbench, sign post, raft and raft site (`structures/`).
- Scallywag – Water and Islands: one palm frond (`structures/palm.png`).
- Eldiran's shoreline: the rhythm of the foam's 8 frames (`sea/foam.png`), redrawn on 2026-12-22 with none of its pixels.
- Tiny, Tiny Heroes – Animals: the seagull (`creatures/seagull.png`).
- Kyrise: the driftwood (redrawn over its log) and rain-cup icons (`items/`).
- DawnLike: the knife icon, redrawn over its dagger (`items/`); its sharks are the shape and colour reference for the own-work shark, none of their pixels copied.
- Kenney: Tiny Dungeon's crab as the shape reference for the own-work land crab, none copied. The Pixel UI Pack's 9-slices were replaced on 2026-11-15 by the own-work window kit (`ui/`, built by `tools/art/ui.py`; `hud-window-kit`).
- Not used by `art-pass`: Scallywag – Ships and Shikashi's icons (both "later" above), and the other Kenney packs.

Everything else under `game/assets/art/` is own work (the crab, the shark, eleven item icons, the palm, fire, lean-to and other structure parts, the dive ripple, the tide pool, the smaller shadows and the added palette ramps), made by the tracked tools in `tools/art/` from hand sources in `tools/art/fixes/`.

## Style guide

- **Palette:** one master palette, at most 64 colours (all taken but one): DawnBringer's 32 plus the tropical, sea and skin ramps the packs need (`game/assets/art/palette/master_palette.png`). Every world image uses only its colours, fully opaque or fully transparent; only drop shadows and shade decals (`shadows/`, `decals/`) use partial alpha. Pack art, DawnLike included, is remapped to it (baked half-transparent shadows removed) and fixed by hand.
- **Outlines:** a closed 1 px outline on every character, creature, item and structure frame, added by the pipeline's rim step (which recolours a piece's own edge ring, or grows one where there is none); none on terrain, water, foam, shadows or decals. The colour goes by family (art-prop-polish D1, owner Q15 (a) and QO1 (a)). Actors (characters, creatures, item icons and pick-ups) are outlined in black, #000000, the only outline colour that reaches 3:1 against deep water. A character is checked as composed, since a hair or outfit part alone has open edges over the body. Structures (palms, the lean-to, the fire, the catcher, the bench, signs, the raft) are outlined in the palette's dark tones, #222034, #45283c or #323c39, whichever the rim step finds nearest, which keeps them a step behind the actors. `check.py` and `test_art_tracked.gd` read the family from the folder (`creatures/` and `items/` black, `structures/` dark tones), and `test_look_composer.gd` checks the composed players.
- **Characters:** figures about 14×29 in 32×32 frames on one fixed feet line (the bottom edge of the standing frame's lowest opaque row) 4 px below the body position, so the walk keeps its bob; down, up and side facings (side mirrored); a head anchor per pose for the name tag, speech bubble, HUD marks and, later, the gull perch. Clothing in a key ramp that a palette swap recolours per player; skin and hair in their own reserved ramps.
- **Frame budget:** at most 6 unique frames per actor or structure animation and facing, at most 4 per creature animation, at most 48 per character, at most 12 fps; holds repeat frames. Terrain, sea and foam overlays (the 8-frame shoreline) are exempt.
- **Terrain:** corner-matched land tiles with a transparent water side and no water or foam of their own; one foam line per shore, drawn on the land side.
- **Creatures:** side-on frames mirrored by facing; animations named after the behaviour states (`circle`, `swoop`, `pinch`…), with `move` and `idle` as fallbacks.
- **Items:** 16×16 icons with the item inside the 14×14 box one pixel in from the edge, one silhouette per item, raised 3 px on the ground (5 px for an item under 8 px tall) over a small shadow.
- **Readability:** on land the dark outline carries the contrast (every outline colour reaches 3:1 against sand, dune and brush); on water, swimmers and the shark fin reach 3:1 against shallows and deep water with their outline ring or their mean colour. Every actor and item has a drop shadow (12×7 for players, 8×4 for pick-ups, 6×3 for the smallest) except swimmers and the shark fin, which are cut at the water line.

## Pipeline

**Tracked folders.** The downloaded packs stay in their git-ignored folders (`game/assets/kenney/`, `oga/`, `itch/`, `audio/ambience/`), which no tracked scene, resource, GDScript or shader under `game/` may name. The game draws only tracked copies under `game/assets/art/<area>/` (`palette`, `terrain`, `decals`, `sea`, `characters`, `creatures`, `items`, `structures`, `shadows`, `fx`, `ui`):

- every folder holding a PNG has a `License.txt` with one block per source, each starting with a `Pack:` or `Work:` line and holding `Author:`, `Licence:`, `Source:` and `Files:`; a pack's source is its page, never a licence deed, and own work reads `Source: 90 Millas (own work)` and `Licence: All rights reserved (see LICENSE)`; vendor text above the first block is kept as it came;
- every PNG is named by a `.tscn` or `.tres` and imports lossless with no mipmaps;
- every pack used has an entry in `game/assets/art/credits.tres` (what the in-game credits show) and a row in `game/assets/CREDITS.md`;
- the tools write only into `game/assets/art/`; `tools/art/fixes/` (hand-fix overlays for the player parts) is pipeline source with its own `License.txt`, never drawn.

**The packs root.** Every art tool takes `--packs <dir>` (default `game/assets`) and reads pack files relative to it. The packs exist only in the checkout that fetched them, so in a git worktree pass the main checkout's `game/assets`, for example `--packs C:/Users/<you>/src/90miles/game/assets`. Run every tool with `python -I` (standard library only; each tool puts its own folder on `sys.path`).

**Fetch the packs.**

```sh
python -I tools/fetch_assets.py --list      # every pack with its folder and licence; downloads nothing
python -I tools/fetch_assets.py --dry-run   # what a run would do; writes nothing
python -I tools/fetch_assets.py             # fetch; prints the page and folder for each itch.io pack,
                                            # exits non-zero until every pack is in place
```

Download each itch.io pack's archive into the folder it names, then run the script again: it unpacks it (a RAR with 7-Zip when `7z` is on `PATH`) and writes the pack's `License.txt` with the source, the licence, the date the licence was read (2026-11-08) and the date it was fetched.

**Make art.**

```sh
python -I tools/art/remap.py <in.png> <out.png> [--map map.json] [--strict] --packs game/assets
python -I tools/art/rim.py <in.png> <out.png> [--cell N] [--outline "#000000"] [--over body.png] [--grow] --packs game/assets
python -I tools/art/compose.py [part ids] --packs game/assets
python -I tools/art/companions.py [part, recolour or overlay ids]
python -I tools/art/fx.py
python -I tools/art/check.py game/assets/art
```

- `remap.py` maps a piece to the master palette, or through a colour map (`--map`, the only way to write a clothing key colour; `--strict` fails on an unmapped colour), drops half-transparent pixels outside `shadows/` and `decals/`, and prints every change.
- `rim.py` gives a piece its closed 1 px outline: it recolours the piece's own edge ring to the nearest outline colour (or the one `--outline` colour), so the piece keeps its size; `--grow` grows a ring round a piece with none, and `--over` rims an overlay against the body sheet it is drawn on. For example, MetroCity's walk sheet in 32 px cells, read through the packs root: `python -I tools/art/rim.py "itch/metrocity/extracted/MetroCity/MetroCity/CharacterModel/Character Model.png" <out.png> --cell 32 --outline "#000000" --packs game/assets`.
- `compose.py` builds the player part sheets listed in `tools/art/look_parts.json` into `game/assets/art/characters/parts/`: cut the walk frames, apply the pose rules of `poses.py`, blend the part's hand fixes, remap, then rim. It fails naming the part and cell when a rule would lose a pixel.
- `beasts.py` paints twenty-eight animals whole (los-bichos-de-nuevo): a body is a top line and a bottom line over x with a swim or a walk in it, and fins, legs, heads and wings are polygons and rows of `paint.py` letters laid on it. `FRAMES` in it says each sheet's cell and which cells each animation plays. It writes the sheets into `tools/art/fixes/creatures/` and, with `--frames game/assets/art/creatures`, the `<id>_frames.tres`; then `creatures.py` rims and copies them. The part of a sea animal below its water line is drawn too: `waterline.gdshader` shows it through the water by the `under_water` share of its `CreatureArtEntry`. Drops of water and foam beside an animal keep no black line (`palette.foam_specks`). `test_beasts.py` says whether the tracked files are the painter's.
- `companions.py` draws the companions' own heads (`hair_papo`, `hair_dayana`, `hair_el_chino`, caras-conocidas) from `tools/art/companions.json` with no pack: each part is its frame 0 per facing written as rows of palette keys, its walk is frame 0 raised by the body's bob, its crouch, swim, downed and dead cells come from the pose rules, and it is rimmed in black over `body_man.png`. The tracked pack hairs `hair_1`, `hair_2`, `hair_4`, `hair_6`, `hair_7` and `hair_cap` rebuild that way pixel for pixel (`test_companions.py`). A re-run writes the same bytes; each part's `.tres` beside it is written by hand. Its `overlays` list draws the companions' status overlays (la-tablilla), 32x32 stills laid over a companion's standing frame while a status holds, from rows of palette keys with no walk, pose or rim, into `game/assets/art/characters/status/` (Dayana's splint, `splint_dayana.png`); the status that shows one names its PNG in the NPC's `.tres`. A part may also be an item (`item_…`, mono-y-pomo), drawn the same way: Papo's flask (`item_flask_papo`) hangs at his belt, which rises with the step like the head. Its `recolours` list makes a part from a tracked outfit sheet and a colour map, keeping every unmapped colour, so the mask, poses and rim are the source's: El Chino's tracksuit (`outfit_tracksuit`) is `outfit_uniform.png` in the clothing key ramp with white trim and sneakers. A map key must be a colour of the source, a value a master palette colour, and the result must keep the pose invariant over the body.
- `fx.py` draws the small effect sprites listed in `tools/art/fx.json` from palette colours alone, with no pack and no hand source: the swim ring (`fx/swim_ring.png`, 3 frames of a 20×5 dashed oval in #ffffff and #cbdbfc, art-sprite-polish D1) and the soft ellipse shadows that have no MetroCity source (`shadows/shadow_23x5.png` for a lying body, D8, and `shadows/shadow_30x11.png` for the raft, art-terrain-polish D3), each in MetroCity's black at alpha 78. A re-run writes the same bytes.
- `check.py` runs the licence, palette, alpha, outline (by family) and import rules over a folder and exits non-zero naming each failing file (`--licence-only` for a folder of pipeline source such as `tools/art/fixes/`).
- `gestures.py` builds the body's gestures (la-gente-se-mueve) from `tools/art/gestures.txt`: each frame names a cell of the 6x5 frame layout and how far its head, trunk and legs move in whole pixels, and draws the arms as rows of letters in key colours (light, dark, skin, wood, foam, rub-out). It writes `game/assets/art/characters/gestures.png` (every different arm drawing once) and `gestures.tres`; `LookComposer` lays them over every composed look, so a new hair, shirt or skin needs no gesture drawn. `--check` says whether the tracked files are the recipe's (`test_gestures.py`).
- `png.py`, `poses.py` and `palette.py` are the tools' shared modules.

**Checks.** CI has no packs, so the GUT tests, which read only tracked files, are the gate; the Python tests cover the tools.

```sh
godot --headless --path game -s res://addons/gut/gut_cmdln.gd -gexit
python -I -m unittest discover -s tools/art -p 'test_*.py'
python -I -m unittest discover -s tools/audio -p 'test_*.py'
python -I -m unittest discover -s tools -p 'test_fetch_assets.py'
```

| Check | What it holds |
| --- | --- |
| `test_downloaded_asset_refs.gd` | no tracked file under `game/` names `res://assets/kenney/`, `oga/`, `itch/` or `audio/ambience/` |
| `test_art_tracked.gd` | every file under `res://assets/art/`: licence blocks with their own source, every PNG referred to, lossless import, palette and whole alpha (the `ui/` kit included), outlines on creature, item and structure frames, frame budgets |
| `test_art_palette.gd` | the master palette (at most 64 colours, all of DB32), the key, skin and slot ramps, the outline set at 3:1 on every land ground, the four slots telling apart |
| `test_art_credits.gd` | `credits.tres`, `CREDITS.md` and every `License.txt` agree: each CC-BY pack credited with its author, "CC BY 4.0", the licence's address and its source page, and every tracked pack listed |
| `test_art_checks.gd` | each rule above fails on its fixture in `game/tests/fixtures/art/` and names the file: a copy without its licence, a licence deed as source, an off-palette pixel, partial alpha outside shadows, an icon without its rim, a lossy import, an outline colour or fin that blends in, water in land tiles, too many frames, two items with one silhouette |

## Priority 1 — needed for the first playable

| Asset | Source | License | Where it goes | How |
| --- | --- | --- | --- | --- |
| Players (and later NPC bases) | MetroCity (32×32 frames); crouch, swim, downed and dead poses hand-edited from it | CC0 | `assets/art/characters/` | manual download, copied when used |
| Beach, dune, brush, rock tiles (16×16) | ArMM1998 Zelda-like set, recoloured, its water strip and foam rim keyed out; islet and diagonal tiles hand-made | CC0 | `assets/art/terrain/` | manual download, copied when used |
| Sea and shoreline | Scallywag water (texture), Eldiran shoreline (foam) | CC0 | `assets/art/sea/` | manual download, copied when used |
| Shark, crab, gull sprites | Own shark (`tools/art/beasts.py`) and crab, Tiny, Tiny Heroes gull | CC BY 4.0 / own | `assets/art/creatures/` | manual download, copied when used |
| Items: rope, jug, coconut, knife, tarp, cup, driftwood, dry grass, inner tube, binoculars, nails, mirror, aloe, lighter | Kyrise and DawnLike icons, hand-made for the rest | CC BY 4.0 / own | `assets/art/items/` | manual download, copied when used |
| Palm, lean-to, workbench, fire, rain catcher, sign post, raft | Hand-made, kitbashed from Scallywag fronds and logs and Zelda-like props | CC0 / own | `assets/art/structures/` | — |
| Portraits: Rodríguez's 32×32 bust for the scene panel (art-guardacostas D10) | Own work, drawn by hand in the master palette (`tools/art/fixes/portraits/`) and built by `tools/art/portraits.py` (`tools/art/portraits.json`) into `assets/art/portraits/` | Own work | `tools/art/` | recipe |
| UI: windows, panels, buttons, slot wells, meter ramps, digits, the spot eye's plate and the patrol warning chips | Own work, built pixel by pixel from the master palette by `tools/art/ui.py` (`tools/art/ui_kit.json`) into `assets/art/ui/` | Own work | `tools/art/` | recipe |
| The logo, "90 Millas" over a wave with its raft (`a-la-entrada`) | Own work, drawn at the screen's own pixels from bars and rounds by `tools/art/logo.py` into `assets/art/ui/title_logo.png` (320×82) | Own work | `tools/art/logo.py` | recipe. The same in both languages; whole over any picture, so a cover can use it |
| Pixel fonts (Spanish accents and ñ required) | Own work since 2026-12-22 (`letra-propia`): "Noventa Chica" at 8 px for the HUD, buttons, fields and every body line, with every key and button name drawn as a key cap; "Noventa Grande" (as `menu_font.tres`) at 16 px for headings, window tabs and large text. Drawn by hand as rows of `#` in `tools/art/letters/` and built by `tools/art/letters.py`. Google Fonts "Press Start 2P" stays as the fallback for a letter they lack | Own work; OFL for the fallback | `assets/fonts/` | recipe; auto for the fallback |
| Sound effects and loops (`sound-pass`, and later `la-bulla`, `el-ambiente`, `el-megafono`): pick-up, hurt, use, low thirst, raft hit, loudhailer, arrival, compass rattle, the cutter's siren, and the night and patrol motor loops | Own work, generated by `tools/audio/sfx.py` from `tools/audio/sounds.json` (standard library only, seeded, rebuilt byte for byte) | Own work | `assets/audio/sfx/`, `assets/audio/loops/` (tracked, each with its `License.txt`) | recipe |
| Sea, wind and thunder recordings (owner Q2 B; each file approved 2026-11-23) | freesound.org, CC0: sea from johnnyguitar01's "kephalonia sea loop.wav" (https://freesound.org/people/johnnyguitar01/sounds/416325/); wind from Tom_Kaszuba's "Wind at Ocean shore." (https://freesound.org/people/Tom_Kaszuba/sounds/659004/); thunder from cognito perceptu's "thunder dry crack rumble.wav" (https://freesound.org/people/cognito%20perceptu/sounds/536903/) | CC0 1.0 | raw downloads in the git-ignored `assets/audio/ambience/`; `tools/audio/recordings.py` (ffmpeg) trims them by `tools/audio/recordings.json` into the tracked `assets/audio/loops/sea.wav`, `loops/wind.wav` and `sfx/thunder.wav`, each with a `License.txt` Pack: block and a `CREDITS.md` row | manual: the owner downloads (Freesound needs a login), then `python -I tools/audio/recordings.py` |

## Priority 2 — content pass

| Asset | Source | License | Notes |
| --- | --- | --- | --- |
| Mangroves, sea grapes, dunes, reef and coral, cliffs, casuarina, wrecks | Hand-made from the Zelda-like and Scallywag pieces | CC0 / own | The first art pass gives these terrains a plain tile; full edge sets come later. Shipped (monte-adentro, 2026-12-22): the inside of scrub, mangrove and hammock (`terrain/thicket.png`, `mud.png`, `leaf_litter.png`, 16 corner shapes by 4 variants, named by `terrain_art.tres` `inland`) and what grows on them and on the rock (`terrain/trees.png`, `shrubs.png`, `low_plants.png`, placed by `growth`), own work. Shipped (el-farallon, 2026-12-22): the bare rock, the cliff's broken teeth and the pebbles (`terrain/penon.png`, `farallon.png`, `chinas.png`, 16 corner shapes by 6 variants) and the cave's chamber (`terrain/tide_chamber.png`), own work |
| Lighthouse, bohío, bunker, wreck interiors | Zelda-like `Inner.png` and `cave.png` for interiors, hand-pixel the rest at the 29 px people scale | CC0 / own | The Zelda-like houses were drawn for a 20 px hero, so doors need resizing |
| Patrol boat, cutter, dinghy, skiff, more rafts | Hand-pixel; Scallywag Ships as a reference only (straight-down, ship scale). Shipped (art-guardacostas D3): the coast guard launch (`creatures/patrol_boat.png`, 4 frames of 96x48) and the squad's dinghy (`creatures/dinghy.png`, 3 frames of 32x16), side-on and mirrored by heading, from `tools/art/fixes/creatures/`; the cutter on the crossing (a-bordo: `creatures/cutter.png`, 4 frames of 96x48, side-on with its bow toward the raft, its searchlight beam drawn in code from the lens pixel); the lighthouse keeper's rowboat (los-remos: `creatures/bote_remos.png`, six 48x32 frames side-on, swamped, bailed and with its oars aboard, played by care stage through `sighting_art.tres`; its deck on the crossing, `structures/bote_remos_deck.png`, three 64x32 frames, whole, worn and breaking, in `structure_art.tres` `route_decks`); the storm key family's boat (el-bote-amarrado: `creatures/bote_familia.png`, six 48x32 frames side-on, moored loose and tied down under its tarp, played by care stage through `sighting_art.tres`; its crossing uses the fishing boat's deck); the smugglers' go-fast boat (los-lancheros: `creatures/lancha_lancheros.png`, two 64x24 frames side-on, beached with its outboards tilted up and the surf lapping at the stern, laid beside the crew by `LanchaLook` from `creatures/lancha_art.tres`, its bow toward them and its stern toward the nearer water), from `tools/art/fixes/` | CC0 / own | More rafts are still to come |
| Almendrón: a 1950s American car seen from above, no make, badge or logo, with four drums lashed under it and a welded propeller; it is a vessel (`Vessel.CAR`), drawn as a car at sea | Hand-pixel (no free pack has it) over four Zelda-like barrels as drums; rough first: `structures/car.png` (64×32, whole, worn and breaking), from `tools/art/fixes/structures/car_*.png` through `tools/art/structures.py` | — | Rare vessel (about 1 run in 4 sees the route); the sprite is the joke. Never copy a real model's grille or badge |
| Surfboard with a sail, with a rider; a board is a vessel (`Vessel.BOARD`), one per rider | Hand-pixel; rough first: `structures/board.png` (16×32, whole, worn and breaking), from `tools/art/fixes/structures/board*.png` through `tools/art/structures.py` | — | No maker's logo on the board |
| Laughing gull perched on a player's head (4–8 frames: circle, land, turn with the player, lift off, hop down, walk), plus the songbird, booby and frigatebird for the ambient birds | Tiny, Tiny Heroes gull as the base, then hand-pixel the perch frames | CC BY 4.0 / own | Sits on each pose's head anchor (decided with the character height, 2026-11-08) |
| Piling with an official board, the raft-for-sale sign, marked and unmarked washed-up rafts, the raft that fills a living room | Hand-pixel | — | The painted mark is a plain stripe, not a real agency's marking or logo |
| Paraje landmarks: the camp's tarp lean-to (`structures/rancho.png`, 48×32, los-parajes), the dead automatic light (`structures/faro_muerto.png`, 24×48) and the pole of names (`structures/palo_de_los_nombres.png`, 16×32, parajes-del-arrecife) | Hand-pixel in the master palette, from `tools/art/fixes/structures/` through `tools/art/structures.py` | Own work | The light's bands are faded paint, not a real agency's marking; the names on the pole's sign are invented |
| Paraje landmarks of una-vez-por-viaje: the bus stop (`structures/parada.png`, 48×40), the billboard (`structures/valla.png`, 64×48), the tray antenna (`structures/antena.png`, 32×56), the straw militiaman (`structures/espantapajaros.png`, 32×40), the sea bicycle (`structures/ciclo_balsa.png`, 56×40) and the refrigerator (`structures/refri.png`, 24×40) | Hand-pixel in the master palette, from `tools/art/fixes/structures/` through `tools/art/structures.py` | Own work | The billboard's lettering is strokes, no real slogan's design; the refrigerator has no maker's mark |
| The dark lighthouse (hay-gente, 2026-12-22): the tower nobody tends (`structures/faro_apagado.png`, 32×80) and the keeper's house shut up (`structures/casa_farero_cerrada.png`, 48×48) | `faro.png` and `casa_farero.png` repainted by hand in the master palette, from `tools/art/fixes/structures/` through `tools/art/structures.py` | Own work | Same foot and lantern as the tended tower; the lit glass, the beams and the lit windows of the other houses are drawn by the game (`faro_tower.gd`, `window_lights.gd`) |
| The fishing village's things (las-cosas-del-caserio, 2026-12-22): two more coats of the house (`structures/casa_pescador_azul.png`, `casa_pescador_guano.png`, 48×48), the wrecked dock (`muelle_pescadores.png`, 80×24), the wedding's arch, table and radio (`boda_arco.png`, `boda_mesa.png`, `boda_radio.png`) and the queue's vessels and list (`cola_cosas.png`, `cola_lista.png`) | Hand-pixel in the master palette, from `tools/art/fixes/structures/` through `tools/art/structures.py` | Own work | Placed by `casa_pescador.tscn`, `decor_art.tres`, `la_boda_look.tscn` and `la_cola_look.tscn`; no real brand on the radio or the bottles |
| The crossing's waterspout and sargassum (la-mar-dibujada, 2026-12-22): `sea/tromba.png` (6 frames of 56×88, the ring of spray at its foot 48 px wide like its lane) and `sea/sargazo.png` (two mats, 2 frames each, 80×24) | Hand-pixel in the master palette, no pure white, from `tools/art/fixes/mood/` through `tools/art/mood.py` | Own work | Drawn by `CrossingHazards` from `CrossingArt.drift_look` |
| The sperm whale and the rain pools (lo-que-quedaba, 2026-12-22): `creatures/cachalote.png` (gliding, the blow, the dive; since los-bichos-de-nuevo 9 frames of 160×64 from `beasts.py`) and `structures/pocetas.png` (56×36, six hollows, flat); the fog's edge is `scenes/art/weather/fog.gdshader`, no picture | Hand-pixel in the master palette, from `tools/art/fixes/` through `creatures.py` and `structures.py` | Own work | Replace the 48×24 whale of `la-fauna-del-cruce` and the 32×16 pools of `la-piedra` |
| The big swell and the cut trail (el-golpe-dibujado, 2026-12-22): `sea/golpe_de_mar.png` (4 frames of 48×96, one stretch of a breaking wave, seamless down the sea) and `terrain/trocha.png` (16 shapes by 2 rows of 16×16: trodden mud with cut stems) | Hand-pixel in the master palette, from `tools/art/fixes/mood/` and `fixes/terrain/` through `mood.py` and `terrain.py` | Own work | Drawn by `CrossingSwellLook` and by `TrochaKeeper` from `trocha_tuning.tres` |
| What a bolt leaves at sea (el-palo-arde, 2026-12-22): `sea/palo_ardiendo.png` (6 frames of 32×48 laid over the mast: the yard burning, then smoking), `sea/rayo_en_el_mar.png` (6 frames of 32×40: the column, the ring, the steam) and a fourth frame of `structures/raft_sail.png` (black rags on a charred yard) | Hand-pixel in the master palette, from `tools/art/fixes/mood/` and `fixes/structures/` through `mood.py` and `structures.py` | Own work | Drawn by `CrossingStrikeLook` and `SailPoint`; the fire's colours are the campfire's |
| The signal mirror's light (el-espejo-brilla, 2026-12-22): `fx/espejo_senas.png` (3 frames of 17×17: the glass turned away, catching the sun, full in it) | Hand-pixel in the master palette, from `tools/art/fixes/mood/` through `tools/art/mood.py` | Own work | Drawn by `MirrorHailLook` from `creatures/sighting_art.tres` |
| The ghost net on the reef's rocky shore, where La Vieja is tangled (`la-red-fantasma`) | Hand-pixel; rough first: `structures/red_fantasma.png` (32×16, one frame: a heap of faded green net with floats, its loose mesh spreading round it), from `tools/art/fixes/structures/red_fantasma.png` through `tools/art/structures.py`; drawn flat on the net's cell by `DecorView` from its look in `structures/decor_art.tres` | own | No maker's mark on the floats |
| The haul-out on the reef's beach, where the stranded launch lies and Papo waits (`el-varadero`) | Hand-pixel; rough first: `structures/varadero.png` (32×16, one frame: two log rollers with their cut ends, a rope coil with a trailing end and a small tar can), from `tools/art/fixes/structures/varadero.png` through `tools/art/structures.py`; drawn flat on the haul-out's cell by `DecorView` from its look in `structures/decor_art.tres` | own | No maker's mark on the can |
| The pit the shovel-oar digs (`la-pala`) | Hand-pixel; rough first: `structures/hueco.png` (32×16, two frames: the open pit with its dug heap, and the pit with a tied cloth at its bottom), from `tools/art/fixes/structures/hueco.png` through `tools/art/structures.py`; drawn flat on its cell by `Hueco` | own | |
| The storm key family's bed (`la-cama`) | Hand-pixel; rough first: `structures/cama_familia.png` (two 24×24 frames: the made cot with its mosquito net knotted up over it, and the cot slept in, the net let down as a tent over a sleeper), from `tools/art/fixes/structures/cama_familia.png` through `tools/art/structures.py`; played by `Bed` from `structures/cama_familia_frames.tres` (`made`, `slept`), slept while anyone lies in it | own | |
| The freighter you walk into (`el-casco-por-dentro`) | Hand-pixel, own work: `structures/casco_piso.png` (384×176, her floors as one picture: steel plates, the galley's lino, the cabin's planks, the camp's ring of stones and mat), `casco_muros.png` (384×181, her walls, cut in a strip a plan row and sorted with whoever walks behind them), `casco_planchas.png` (four 16×16 frames of a rotten plate: two whole, one bent, one gone), `casco_lona.png` (the camp's tarp), `casco_caseta.png` (the deckhouse and funnel) and `sign_pintada.png`, from `tools/art/fixes/structures/`. The floor and wall sheets follow `hull_carguero.tres` cell by cell: a changed plan needs them redrawn, and `test_el_casco_por_dentro_solo.gd` fails until they are | own | |
| The captain's chest (`el-cofre-del-capitan`) | Hand-pixel, own work: `structures/cofre_capitan.png` (four 26×28 frames: shut, then the top, middle and bottom drawer out) | own | |
| The drowned engine (`la-sala-de-maquinas`) | Hand-pixel, own work: `structures/casco_motor.png` (two 40×28 frames: the freighter's diesel with the outboard chained on it, and without; drawn through the water by `HullLook`) | own | |
| The drowned man (`el-ahogado`) | Hand-pixel, own work: `structures/ahogado.png` (three 44×30 frames: lashed to his raft with his cap over his face and the packet in his pocket, under stones with a cross and the cap, and as found with the pocket empty), `items/cartas_de_la_yuma.png` (16×16, the letters in their plastic) | own | |
| Weather: rain, fog, lightning sprites/particles | Godot particles; Kenney "Particle Pack" for textures, palette-snapped. The fog is drawn in code (`fog_overlay.gd`), no file | CC0 | |
| HUD meter and status icons | Shikashi's icons reduced to the palette, or hand-made | CC BY 4.0 / own | Credit Matt Firth (shikashipx) and game-icons.net if used |
| Real players for the music (tres, trumpet, congas) | a commission, or CC0 recordings of single notes | CC0 or commissioned | An option, not a need: the music is written and synthesised in-house (`la-banda`). Never a real song |
| Portraits for NPCs (dialogue) | Drafted, then cleaned by hand to the master palette, or commissioned | — | 8 important NPCs + 8 minor; no real people |
| Voice: cloned Cuban voices (v3) | Chatterbox (MIT) with your own recordings | — | Record friends/family with written permission |
| Runtime TTS (v3) | Kokoro (Apache 2.0) | — | Spanish voices exist; test the accent |

## Not to use

- Mixamo, Quaternius and Poly Haven are 3D; skip them for this 2D game.
- Kenney "Generic Items" and "UI Pack" in the world: they are flat vector art at 20–110 px and clash with 16×16 pixel art.
- Art from the reference games (Shattered Pixel Dungeon, Brogue CE, DCSS): ideas only.
- Any sprite of a real brand, flag of a real political party, or real person's likeness.
- Any music under a Non-Commercial or No-Derivatives license.

## Sources

- Kenney: https://kenney.nl/assets (all CC0; "Kenney Game Assets All-in-1" bundles everything, free)
- OpenGameArt: https://opengameart.org (filter by CC0)
- itch.io: https://itch.io/game-assets/free/tag-pixel-art (check each license)
- Google Fonts: https://fonts.google.com
- Freesound: https://freesound.org (filter license = CC0)
- Free Music Archive: https://freemusicarchive.org

## Credits file

`game/assets/CREDITS.md` lists every pack, author, license and URL. Update it whenever a pack is added. CC-BY packs must be credited in the in-game credits screen too, each line with the source page and the licence's address (`https://creativecommons.org/licenses/by/4.0/`), because `CREDITS.md` and the `License.txt` files do not ship in an exported build (DawnLike: DragonDePlatino and DawnBringer; Tiny, Tiny Heroes – Animals: Kacper Woźniak; Kyrise; Shikashi: Matt Firth and game-icons.net, once used). CC BY 4.0 forbids DRM that restricts the licensed files; the raw files stay available in this repository.
