# Asset credits

Every third-party asset in `game/assets/`, its author, license and source. Update this file whenever a pack is added (see `docs/ASSETS.md`). CC-BY assets must also appear on the in-game credits screen, which reads `game/assets/art/credits.tres` (this file and the `License.txt` files do not ship in an exported build). `test_art_credits.gd` checks that every pack block in a `License.txt` under `game/assets/art/` has an entry there and a row here with its author and source, and, for CC BY, "CC BY 4.0".

Kenney packs are fetched by `python -I tools/fetch_assets.py` and are git-ignored (`game/assets/kenney/`); each pack folder keeps its own `License.txt`.

## Packs

| Pack | Author | License | Source | Local folder |
| --- | --- | --- | --- | --- |
| Roguelike Characters | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/roguelike-characters | `kenney/characters/roguelike-characters/` |
| Tiny Dungeon | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/tiny-dungeon | `kenney/characters/tiny-dungeon/` |
| Roguelike/RPG Pack | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/roguelike-rpg-pack | `kenney/tiles/roguelike-rpg-pack/` |
| Generic Items | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/generic-items | `kenney/items/generic-items/` |
| UI Pack | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/ui-pack | `kenney/ui/ui-pack/` |
| Pixel UI Pack | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/pixel-ui-pack | `kenney/ui/pixel-ui-pack/` |
| Interface Sounds | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/interface-sounds | `kenney/audio_sfx/interface-sounds/` |
| Impact Sounds | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/impact-sounds | `kenney/audio_sfx/impact-sounds/` |
| Particle Pack | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/particle-pack | `kenney/particles/particle-pack/` |
| DawnBringer's 32-colour palette (DB32) | DawnBringer | None stated (a published list of 32 colours, credited as a courtesy) | https://lospec.com/palette-list/dawnbringer-32 | `art/palette/master_palette.png` and `master_palette.gpl` (entries 1-32) and the DB32 colours of `player_ramps.png` and `skin_ramps.png`, unmodified (tracked; license: `art/palette/License.txt`) |
| Terrain tiles (Zelda-like tilesets and sprites, `gfx/Overworld.png`: the beach, grass-on-sand, bush and seven ground tiles) | ArMM1998 | CC0 1.0 | https://opengameart.org/content/zelda-like-tilesets-and-sprites | `art/terrain/sand.png`, `dune.png`, `brush.png`, `plain.png` and their `_shore` sheets, modified: recoloured to the master palette, the baked water and foam keyed out, cut and put together by corner mask; its sand outline also shapes `art/sea/foam.png` and `art/decals/shade.png` (tracked copies; license: `art/terrain/License.txt`) |
| Sea texture (Scallywag - Water and Islands 1.0, `Water and Island tiles.png`: the 32x32 deep-water block at x 224, y 0) | Foozle, commissioned from Pixel Carvel | CC0 1.0 | https://foozlecc.itch.io/scallywag-water-islands | `art/sea/water.png`, modified: recoloured to four palette colours (tracked copy; license: `art/sea/License.txt`) |
| Shoreline foam (16x16 Shoreline Wave Animation Tiles, `cc0waveanimtiles16x16.png`: the 8 straight frames) | Eldiran | CC0 1.0 | https://opengameart.org/node/144858 | `art/sea/foam.png`, modified: only the white kept, wrapped round each sand shape and tinted (tracked copy; license: `art/sea/License.txt`) |
| Drop shadow (MetroCity Free Top Down Character Pack 1.0, `CharacterModel/Shadow.png`: its 12x7 ellipse) | JIK-A-4 | CC0 1.0 | https://jik-a-4.itch.io/metrocity-free-topdown-character-pack | `art/shadows/shadow_12x7.png`, cut out of the 32x32 frame, colour and alpha unchanged (tracked copy; the 8x4 and 6x3 shadows beside it are own work; license: `art/shadows/License.txt`) |
| Seagull (Tiny, Tiny Heroes - Animals, `animals/spritesheet.png`: the seagull, columns 8-15 of rows 15-17) | Kacper Woźniak (thkaspar) | CC BY 4.0 | https://thkaspar.itch.io/tth-animals | `art/creatures/seagull.png`, recoloured to the master palette, with a wing highlight and white tail tip recoloured in its back facing (modified; tracked copy; license: `art/creatures/License.txt`) |
| Shark reference (DawnLike - 16x16 Universal Rogue-like tileset v1.81, `Characters/Aquatic0.png` and `Objects/Effect0.png`: the sharks' grey ramp and the water bursts) | DragonDePlatino; palette by DawnBringer | CC BY 4.0 | https://opengameart.org/content/dawnlike-16x16-universal-rogue-like-tileset-v181 | none copied: `art/creatures/reef_shark.png`, its fin, body and strike spray, is own work drawn after them (license: `art/creatures/License.txt`) |
| Crab shape reference (Tiny Dungeon, `Tiles/tile_0110.png`) | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/tiny-dungeon | none copied: `art/creatures/land_crab.png` is own work drawn after its proportions (license: `art/creatures/License.txt`) |
| Item icons (Kyrise's Free 16x16 RPG Icon Pack v1.3, `icons/16x16/wood_01a.png` and `cup_01a.png`) | Kyrise | CC BY 4.0 | https://kyrise.itch.io/kyrises-free-16x16-rpg-icon-pack | `art/items/driftwood.png`, modified: redrawn by hand over the log's silhouette as bleached tan wood with new grain and end ring (`tools/art/fixes/items/driftwood.png`); `rain_cup.png`, modified: remapped to the master palette; both outlined in black by `tools/art/items.py` (tracked copies; license: `art/items/License.txt`) |
| Platino (DawnLike v1.81, `Characters/Reptile0.png`: Platino, x 48, y 192) | DragonDePlatino; palette by DawnBringer | CC BY 4.0 | https://opengameart.org/content/dawnlike-16x16-universal-rogue-like-tileset-v181 | `art/creatures/platino.png`, modified: recoloured to the master palette and outlined in black by `tools/art/creatures.py`; shape unchanged; hidden on the hidden cay's chest ledge, as the pack's README asks (license: `art/creatures/License.txt`) |
| Item icon (DawnLike v1.81, `Items/ShortWep.png`: the dagger) | DragonDePlatino; palette by DawnBringer | CC BY 4.0 | https://opengameart.org/content/dawnlike-16x16-universal-rogue-like-tileset-v181 | `art/items/knife.png`, modified: redrawn by hand over the dagger with a wider steel blade, a bolster and a wooden handle (`tools/art/fixes/items/knife.png`), outlined in black by `tools/art/items.py` (tracked copy; `rope.png` and the other icons are own work; license: `art/items/License.txt`) |
| Structure pieces (Zelda-like tilesets and sprites, `gfx/Overworld.png`: the barrel, the bench, the plain sign board and the log) | ArMM1998 | CC0 1.0 | https://opengameart.org/content/zelda-like-tilesets-and-sprites | `art/structures/rain_catcher.png`, `workbench.png`, `sign_post.png`, `raft.png`, `raft_site.png`, `car.png`, modified: recoloured to the master palette, shadows keyed out, cut and joined, with own-work parts (tracked; license: `art/structures/License.txt`) |
| Palm fronds (Scallywag - Water and Islands 1.0, `Water and Island tiles.png`: the single frond) | Foozle, commissioned from Pixel Carvel | CC0 1.0 | https://foozlecc.itch.io/scallywag-water-islands | `art/structures/palm.png`, modified: recoloured and flipped as the crown's two front fronds; the trunk and the other fronds are own work (tracked; license: `art/structures/License.txt`) |
| Player character parts (MetroCity Free Top Down Character Pack 1.0, `CharacterModel/Character Model.png` rows 0 and 2, `Hair/Hairs.png` bands 0-7, `Outfits/Outfit5.png`) | JIK-A-4 | CC0 1.0 | https://jik-a-4.itch.io/metrocity-free-topdown-character-pack | `art/characters/parts/` (modified: cut to the frame layout, posed, recoloured to the master palette, rimmed, the outfit's shoes dropped; knees and shut eyes hand-fixed; license: `art/characters/parts/License.txt`) |

## Art direction C packs (downloaded 2026-11-08)

Downloaded by hand with the owner's permission into git-ignored folders (`game/assets/oga/`, `game/assets/itch/`); each pack folder keeps its archive, a `License.txt` with the source page, the licence and the date read, and an `extracted/` folder. The `art-pass` change copies only the files it uses into `game/assets/art/<area>/` with their licence and adds a row to the Packs table above for each tracked copy, saying whether it was modified. The CC-BY packs must also be credited on the in-game credits screen.

| Pack | Author | License | Source | Local folder |
| --- | --- | --- | --- | --- |
| MetroCity Free Top Down Character Pack (1.0 and 2.0) | JIK-A-4 | CC0 1.0 | https://jik-a-4.itch.io/metrocity-free-topdown-character-pack | `itch/metrocity/` |
| Zelda-like tilesets and sprites | ArMM1998 | CC0 1.0 | https://opengameart.org/content/zelda-like-tilesets-and-sprites | `oga/zelda-like/` |
| Scallywag - Water and Islands (1.0) | Foozle, commissioned from Pixel Carvel | CC0 1.0 | https://foozlecc.itch.io/scallywag-water-islands | `itch/scallywag-water-islands/` |
| Scallywag - Ships (1.0) | Foozle, commissioned from Pixel Carvel | CC0 1.0 | https://foozlecc.itch.io/scallywag-ships | `itch/scallywag-ships/` |
| 16x16 Shoreline Wave Animation Tiles | Eldiran | CC0 1.0 | https://opengameart.org/node/144858 | `oga/eldiran-shoreline/` |
| DawnLike - 16x16 Universal Rogue-like tileset v1.81 | DragonDePlatino; palette by DawnBringer | CC BY 4.0 (the OpenGameArt licence field and the pack's own `README.txt`) | https://opengameart.org/content/dawnlike-16x16-universal-rogue-like-tileset-v181 | `oga/dawnlike/` |
| Tiny, Tiny Heroes - Animals | Kacper Woźniak (thkaspar) | CC BY 4.0 | https://thkaspar.itch.io/tth-animals | `itch/tth-animals/` |
| Kyrise's Free 16x16 RPG Icon Pack (v1.3) | © 2018 Kyrise | CC BY 4.0 | https://kyrise.itch.io/kyrises-free-16x16-rpg-icon-pack | `itch/kyrise-icons/` |
| Shikashi's Fantasy Icons Pack v2 | Matt Firth (shikashipx); based on game-icons.net designs | CC BY 4.0 (game-icons.net: CC BY 3.0) | https://shikashipx.itch.io/shikashis-fantasy-icons-pack | `itch/shikashi-icons/` |

## Sound

Every sound file the game plays and where it came from (openspec change `sound-pass`). `test_sound_credits.gd` checks that each sound file under `game/assets/audio/sfx/` and `game/assets/audio/loops/` is named in its folder's `License.txt` and in this table. Each recording has its own row with its author, licence and source page; the owner approved each file before it was downloaded (owner Q2 B, 2026-11-23).

| Sound | Author | License | Source | Local files |
| --- | --- | --- | --- | --- |
| kephalonia sea loop.wav (Freesound 416325) | johnnyguitar01 | CC0 1.0 (Creative Commons 0) | https://freesound.org/people/johnnyguitar01/sounds/416325/ | `audio/loops/`: `sea.wav`, made by `tools/audio/recordings.py` from `tools/audio/recordings.json` (license: `audio/loops/License.txt`) |
| Wind at Ocean shore. (Freesound 659004) | Tom_Kaszuba | CC0 1.0 (Creative Commons 0) | https://freesound.org/people/Tom_Kaszuba/sounds/659004/ | `audio/loops/`: `wind.wav`, made by `tools/audio/recordings.py` from `tools/audio/recordings.json` (license: `audio/loops/License.txt`) |
| thunder dry crack rumble.wav (Freesound 536903) | cognito perceptu | CC0 1.0 (Creative Commons 0) | https://freesound.org/people/cognito%20perceptu/sounds/536903/ | `audio/sfx/`: `thunder.wav`, made by `tools/audio/recordings.py` from `tools/audio/recordings.json` (license: `audio/sfx/License.txt`) |
| Generated sound effects | 90 Millas (own work) | All rights reserved (see LICENSE) | `tools/audio/sfx.py` from `tools/audio/sounds.json` | `audio/sfx/`: `pickup.wav`, `hurt_hit.wav`, `hurt_big.wav`, `hurt_drain.wav`, `use_done.wav`, `thirst_low.wav`, `raft_hit.wav`, `loudhailer.wav`, `arrival.wav`, `compass_rattle.wav`, `footstep.wav`, `step_rock.wav`, `step_brush.wav`, `step_mud.wav`, `step_wet.wav`, `step_wood.wav`, `step_steel.wav`, `campana_boya.wav`, `ficha_domino.wav`, `swim_stroke.wav`, `oar_stroke.wav`, `work_wood.wav`, `work_sand.wav`, `work_leaf.wav`, `hit_flesh.wav`, `hit_shell.wav`, `hit_fish.wav`, `creature_death.wav`, `swing.wav`, `crab_click.wav`, `shark_lunge.wav`, `moray_rise.wav`, `moray_bite.wav`, `jelly_sting.wav`, `picua_dart.wav`, `gull_squawk.wav`, `hutia_squeak.wav`, `boss_sting.wav`, `boss_rage.wav`, `big_splash.wav`, `dolphin_chatter.wav`, `boat_horn.wav`, `net_cut.wav`, `munch.wav`, `fire_light.wav`, `locker_open.wav`, `page_turn.wav`, `keepsake_pick.wav`, `rooster.wav`, `refuse.wav`, `ui_tick.wav`, `build_done.wav`, `cutter_siren.wav`, `botija_note.wav`, `guamo.wav`, `swell_call.wav`, `swell_crash.wav`, `voice_call.wav`, `motor_catch.wav`, `dog_bark.wav`, `gull_scream.wav`, `rite_bell.wav`, `smoke_crackle.wav`, `trade_done.wav`, `radio_sintonia.wav`, `tide_flood.wav`, `tide_ebb.wav`, `tide_surge.wav`, `generator_cough.wav`, `whale_blow.wav`, `remora_suck.wav`, `snake_hiss.wav`, `dog_growl.wav`, `mosquito_whine.wav`, `gofast_motor.wav`, `line_bite.wav`, `line_snap.wav`, `wings_up.wav`, `crab_scurry.wav`, `morale_up.wav`, `morale_down.wav`, `deck_creak.wav`, `deck_break.wav`, `sail_cloth.wav`, `sail_rip.wav` (license: `audio/sfx/License.txt`) |
| Generated sound loops | 90 Millas (own work) | All rights reserved (see LICENSE) | `tools/audio/sfx.py` from `tools/audio/sounds.json` | `audio/loops/`: `night.wav`, `patrol_motor.wav`, `surf.wav`, `monte.wav`, `laguna.wav`, `birds_day.wav`, `rain.wav`, `drone_buzz.wav`, `plane_engine.wav`, `generator_hum.wav`, `jetski_motor.wav`, `pesquero_motor.wav`, `manglar.wav`, `ranas.wav`, `rompiente.wav`, `murmullo.wav` (license: `audio/loops/License.txt`) |
| Music | 90 Millas (own work) | All rights reserved (see LICENSE) | `tools/audio/music.py` from the scores in `tools/audio/score/`, played by `tools/audio/band.py` | `audio/loops/`: `song_son.ogg`, `song_guaguanco.ogg`, `song_bolero.ogg`, `ending_todos.ogg`, `ending_llegada.ogg`, `ending_solo.ogg`, `ending_devuelto.ogg`, `ending_nino.ogg`, `ending_quedaron.ogg`, `ending_lost.ogg`, `music_title.ogg`, `music_night.ogg`, `music_danger.ogg`, `music_patrol.ogg`, `music_boss.ogg`, `radio_faena.ogg`, `radio_concurso.ogg`, `fiesta.ogg` (license: `audio/loops/License.txt`); `audio/sfx/`: `landing_tune.ogg`, `lost_tune.ogg` (license: `audio/sfx/License.txt`) |

## Fonts

| Font | Author | License | Source | Local file |
| --- | --- | --- | --- | --- |
| Press Start 2P | The Press Start 2P Project Authors (CodeMan38) | SIL OFL 1.1, Reserved Font Name "Press Start 2P" | https://github.com/google/fonts/tree/main/ofl/pressstart2p | `fonts/PressStart2P-Regular.ttf` (license: `fonts/PressStart2P-OFL.txt`) |
| Pixelify Sans | The Pixelify Sans Project Authors | SIL OFL 1.1 | https://github.com/google/fonts/tree/main/ofl/pixelifysans | `fonts/PixelifySans[wght].ttf` (license: `fonts/PixelifySans-OFL.txt`) |

## Not yet downloaded

Listed in `docs/ASSETS.md` but still to source (manual download, license checked per pack):

- Rain (freesound.org, CC0 filter; needs a login). The sea, wind and thunder recordings are in the Sound table above.
- Priority 2 content-pass art and music.
