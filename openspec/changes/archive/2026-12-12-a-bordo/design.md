# Design: a-bordo

## Shape

Three follow-ups, each built on what exists. Nothing new travels on the network, and no autoload is added.

- **Companions aboard.** A new drawing node, `CrossingCompanionsLook` (`scenes/crossing/crossing_companions_look.gd`), is added by `Crossing.setup` as its child `Companions`, beside `CrossingCutterLook`.
  - Each frame it finds the run's companion keeper by the `companion_keepers` group (never by class: a typed reference loads the island in a cycle, papo D13) and asks `aboard_with(crossing.peers())`.
  - It draws one `Sprite2D` per companion from `NpcLookData.pose_frame_of(id, animation)`: the composed look's frame 0 of that animation, its clothing recoloured and cached per id and animation.
- **The warning.** Two pieces:
  - `CompanionKeeper.staying(route, anchor, rider_count)` and `staying_names(...)`: the boarding rule of `board`, on every peer, read from the synced bodies.
  - `InteractPrompt.companion_lines(...)` and `stay_line(...)`: the prompt finds the keeper by group, counts the riders with `RouteLauncher.riders` and formats the line. It is called for a raft's launch interactable and for a `RouteSighting` that is `ready_to_ride()`.
- **The cutter.** The pieces:
  - `tools/art/fixes/creatures/cutter.png`, a hand source of four 96x48 frames;
  - a `cutter` entry in `creature_sheets.json`, built by `creatures.py` (rimmed in black like every creature) into `game/assets/art/creatures/cutter.png`;
  - `cutter_frames.tres` (`call`, `sweep`, `chase`, `leave`);
  - three new fields on `GuardacostasArt`: `cutter_frames`, `cutter_cell`, `cutter_lamp_px` (and `cutter_water_row`).

  `CrossingCutterLook` keeps its placement (`hull_share`, now `hull_rect`). It shows the hull as a `Sprite2D` child (`Hull`, water-line shader) and draws only the beam in `_draw`.

## Decisions

1. **Drawn from the record, not from a body.** Decided: the companion aboard is a drawing on every peer, built from the keeper's record (`where` = ABOARD, `riders`), with no body and no synchronizer at sea, because:
   - the host already sends that record (`receive_member`) to every client and to a joiner (`tell_joiner`);
   - a body at sea would carry an interact point, an Ánimo aura and a skill read by group, and every one of those would then work across the sea by accident.

   The crossing is matched by riders, not by route id, because the client's record has no route id. A crossing's riders are exactly the peers its companions boarded with, and two crossings under way never share a rider.
2. **Seated, in the crouch frame.** Decided: seated companions use the composed look's `crouch_down` frame 0, because the people parts have no sitting pose, and a crouch on a deck reads as sitting at 16 px. It costs no new pixels and keeps each companion's own clothing ramp. The `idle_down` standing frame would read as a fifth rider who cannot be moved.
3. **Where they sit.** Decided: four seats near the deck's ends, (±24, +3) then (±18, −5) px from its centre. The riders' spots run from −12 to +12 px across the middle, so a seated companion never covers a rider or a paddle point (6 px inside each end). The look sits at z −18: over the deck and its fittings (−20, −19), under the riders.
4. **Swimming beside.** Decided: on a swimmers' route (`riders_swim`), a board route, or once the shared deck is broken, a companion is drawn in `swim_down`. It sits 12 px east of the deck (or of the boards, or of the sea's centre), the next ones 14 px apart. It is cut by the water-line shader at the line a swimming player is cut at (`BodyArt.water_row + swim_drop_px`), with a 1 px bob on the crossing clock. The brief asked for this only if cheap, and it is: two textures and one shader material.

   It is a drawing relative to the deck, with no position, no AI and no sharks, because hazards and bites are aimed at riders' bodies (papo D7: only thirst hurts a companion in v1). A board route seats nobody: the boards are one per player, so a companion on one swims.
5. **The meters wait at sea.** Decided: they keep waiting (papo D14 stands), because:
   - a crossing lasts 40–120 s. At the players' base rate ×1.5 that is a point or two of thirst, which a full flask covers, so running them would change almost nothing;
   - with no body at sea there is no badge to warn the party. A meter that could kill a companion out of sight would be unfair;
   - running them would need a second way to sync a companion's state with no body.

   The references agree: SPD holds allies between floors and Brogue keeps followers in transit, neither acting meanwhile. `test_a_bordo_solo.gd` checks that his thirst is the same ten seconds into the crossing.
6. **Nothing new on the network.** Decided: no RPC or synced property is added, because the record and the crossing (its riders, integrity, route, clock) already reach every peer. A late joiner gets both from the existing join path. So every peer draws the same seats from the same data.
7. **Who stays, by the boarding rule.** Decided: the warning names a companion when the launch would not take it, by the rule `board` uses. Either it stands beyond `board_radius_tiles` of the launch point, or `may_ride` refuses it after the riders and the companions before it, in the order they joined. That covers a full turtle, a swimmers' route for Dayana's ankle, and a vessel the companion is not allowed on. "Not near" alone would promise a seat that `board` then refuses.

   The riders are counted with `RouteLauncher.riders` from the local player's view, and at least one (the player looking at the prompt).
8. **Where the line shows.** Decided: on a built raft's launch interactable, and on a carrier's prompt once it is `ready_to_ride()`: the wreck's launch, Vieja and the fishing boat. These are the two ways a player starts a route with a hold. An item-use route (the binoculars' swim) has no prompt to carry it. While the hold is running the prompt keeps only its first line, as it already does.
9. **The words.** Decided:
   - "%s se queda", "%s y %s se quedan", and "Se quedan %d compañeros" when there are more than two or two names run past 29 glyphs ("Dayana y El Chino se quedan" fits in Spanish, not in English);
   - English: "%s stays behind", "%s and %s stay behind", "%d companions stay behind";
   - they are HUD text lines (`hud_text.tres`, listed in `HudText.LINES`), so a translation needs no script.

   Plain words, not slang: it is a HUD hint, where the brief's own line is "Papo se queda".
10. **A warning, never a refusal.** Decided: the line never blocks the launch, because leaving a companion can be a choice (a dry flask, no seat on Vieja). The launch warning for patrols already works this way (inventory-hud "Launch warning").
11. **Found by group.** Decided: the prompt and the look find the keeper by the `companion_keepers` group with the same `multiplayer`, and call it by method name, because a typed reference from a UI or crossing script to `CompanionKeeper` pulls `NpcKeeper` and `IslandTravel` into their load (the import's "Busy" loop papo D13 met).
12. **The cutter's sheet.** Decided: four 96x48 frames (6x3 tiles), side-on with the bow toward +x, mirrored on the east side so the bow faces the raft:
    - frame 0: the lamp dark;
    - frame 1: the lamp lit;
    - frame 2: lit, with bow foam and stern wash;
    - frame 3: as 2, with the mast's siren lit.

    The animations are `call` [1, 0], `sweep` [1], `chase` [3, 2] and `leave` [2]. The hull is grey with a black boot top, portholes, a long white house and bridge, an orange rescue boat under its davit, a funnel, and a mast with a radar bar and a siren, with no mark, flag or lettering. It is bigger and taller than the patrol launch (96x48 too, but filled to the edges), and it is the same service's grey.

    It is a creature sheet, because the cutter is an actor (black outline, art-prop-polish D1) and the patrol launch is one too. `creatures.py` rims it, and `check.py` and `test_art_tracked.gd` check its palette and edges.
13. **Frames picked from the clock.** Decided: `CrossingCutterLook.animation_for(phase)` and `frame_index(phase, elapsed_s)` choose the frame, on a 0.6 s blink with half of it lit, instead of an `AnimatedSprite2D` playing on its own. The crossing clock is the same on every peer, so the lamp blinks in step everywhere, as the drawn lamp did. The hull is a `Sprite2D` showing that frame's texture.
14. **The beam stays code.** Decided: the searchlight is drawn in `_draw` under the hull, because the brief asks for it and its lane moves every frame:
    - a translucent cone from the sheet's lens pixel (`GuardacostasArt.cutter_lamp(mirrored)`) to the lane's band at the hull's foot;
    - the band down to the sea's bottom;
    - a bright core line.

    The band now starts at the hull and not at the sea's top, so no beam shows above the cutter.
15. **No fallback.** Decided: the drawn rectangles are removed. Without the sheet nothing is drawn (`HULL_TILES` only sizes the rect for the beam), because the pipeline keeps no code fallback for any creature sheet: `PatrolLook` hides the launch without its frames. The beam's placement does not depend on the art.
16. **Water line.** Decided: the hull's rows from 41 down are cut by the water-line shader (`cutter_water_row = 41`, the foam colour of the crossing's deck), because the deck and the boards sit in the sea the same way. Without it the cutter would sit on the water like a sticker.
17. **Size and placement.** Decided: the hull's rect is the art's cell (96x48) in place of the drawn 2x4 tiles. The placement (`ROW_ABOVE_TILES`, the edge, near and out x) is unchanged, so the chase still closes from the sea's edge to a tile beside the deck. A 96 px hull at the east edge starts at x 288 of 384, and the deck ends at 256, so the chase still moves.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**:
  - `actors/mobs/Mob.java`, `holdAllies` / `restoreAllies`: allies are held off the map between floors and act on nothing meanwhile. Borrowed: a companion aboard has no body and its meters wait (D5). Rejected: drawing nothing in between. A crossing is played, not skipped, so the companion is shown on the deck.
  - `sprites/CharSprite.java`, `play` / `idle`: a sprite shows the animation its state picks. Borrowed: the cutter's frame follows its phase (D13).
- **Brogue CE**:
  - `src/brogue/RogueMain.c`, `startLevel` (followers get `STATUS_ENTERS_LEVEL_IN` by their distance to the stairs) and `src/brogue/Architect.c`, `restoreMonster`: followers near the stairs travel with the player, and one too far behind arrives later or not at all. Borrowed: the boarding radius decides who comes. Rejected: a delayed arrival. A companion either boards or stays, and the prompt says which (D7).
  - `src/brogue/Movement.c`, the `confirm(...)` asks before risky moves ("Risk stumbling into lava?", attacking a discordant ally): Brogue warns before an act with a cost. Borrowed: say the cost before the act. Rejected: a yes/no dialog. A real-time co-op prompt line warns without stopping play (D10).
- **DCSS**:
  - `crawl-ref/source/files.cc`, `_grab_followers_and_expire_summons`: allies that cannot take the stairs are counted, and the game says they stay behind ("Your mindless puppet stays behind"). Borrowed: naming the companions a departure leaves (D9). Rejected: telling the player after the fact. Our line shows before the launch.
  - `crawl-ref/source/tilepick.cc`, `tileidx_monster_base(type, mon_id, in_water, ...)`: a monster in water is drawn with a different tile. Borrowed: a companion in the water is drawn swimming, cut at the water line (D4).
- **Don't Starve Together** (wiki pages *Boat* and *Wormhole*): players and their followers stand on a boat's deck and are drawn there while it sails; followers near a player come through a wormhole with them, and those too far stay behind. Borrowed: followers visible on the vessel, and nearness deciding who comes (D1, D7). Rejected: followers walking about the deck, and DST's lack of a warning. Our line names who stays. Our notes in `docs/REFERENCE_DST.md` (boats and creatures) already pointed at a crew that rides together.

## Risks

- A companion drawn on the deck can be covered by a rider standing at the deck's end. The seats are clear of the riders' own spots, and a rider who walks there covers the companion, as the fittings are covered.
- The warning reads the local player's view of who rides. In co-op, a teammate who arrives at the launch at the last moment can change who has room after the line was read. The host's `board` decides.
- The cutter's sheet is rough first: hand-made in the master palette, one pass.
