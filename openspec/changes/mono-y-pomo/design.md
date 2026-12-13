# Design: mono-y-pomo

## Context

- A look is composed back to front from a body, an outfit, a hair and an item (`LookComposer`). Each layer is a `LookPart` on the 320×128 frame layout: rows 0–2 are the down, side and up facings, each with six walk frames, two crouch frames and two swim frames, and row 3 holds the lying cells. An NPC's clothing in the key ramp is then recoloured to their own four shades (`NpcLookData.clothing`).
- The tracked outfits are `outfit_tee_shorts` (key ramp, bare arms and legs) and `outfit_uniform`. The uniform is MetroCity's Outfit5 with its shoes kept, in four olives and #222034 boots (art-guardacostas D2). It is the only cut with long sleeves, trousers and shoes.
- The item layer exists (`PlayerLookData.item_id`, `LookPart.Layer.ITEM`), but no part uses it yet. caras-conocidas D1 kept it for "the signature item (Papo's flask, one day)".
- `tools/art/companions.py` draws a part from frame 0 per facing (rows of palette keys). It raises frame 0 by the body's bob for the walk, makes the other cells with the pose rules, rims the part in black over `body_man.png` and checks the pose invariant.
- El Chino's shades are #d77bba (highlight), #76428a (base), #45283c (shade) and #222034 (line). His cap is pink with a white brim.

## Decisions

### D1. The tracksuit is the uniform's cut, recoloured
Decided: `outfit_tracksuit` is `outfit_uniform.png` with a colour map. The uniform is the only cut with long sleeves, long trousers and shoes. Its legs move differently in every walk frame, so a new cut drawn from rows of keys would mean hand-drawing all 33 cells; the bob only works for parts that ride the body, like a head. A colour map is a pure function of each pixel, so the mask, the poses and the rim stay the uniform's, cell for cell. Rejected: `compose.py` from MetroCity's Outfit5 again, because it needs the pack and CI has none. Also rejected: a hand-painted PNG, which gives no rebuild proof.

### D2. The map: his shades with white trim and white sneakers
Decided:

| Uniform colour | Becomes | Why |
| --- | --- | --- |
| #8f974a olive highlight (shoulders, side seams) | #ffffff | white trim |
| #4b692f olive base | #5ef0bc, key base (his #76428a) | the set's purple |
| #524b24 olive shade | #2bb88a, key shade (his #45283c) | folds |
| #323c39 darkest olive | #157a5c, key line (his #222034) | belt and creases |
| #222034 boots | #ffffff | white sneakers |

The key highlight is not used, so his pink stays on the cap, and the set reads as purple under it. This was chosen from three previews at ×3 (`/tmp` contact sheets, 2026-12-12). Rejected: the whole set in his pink, because next to the pink cap it read as pyjamas. Also rejected: pink trim, which disappeared against the purple at ×3. Keeping the dark boots was rejected too, because they read as the soldiers'. The trim is one plain line where the uniform's highlight was, with no stripes and no mark of any brand (CLAUDE.md: no logos).

### D3. He never reads as a soldier
Decided: the cut is shared, but in every pose almost every coloured pixel of the suit differs from each soldier's figure at the same place (tested: at least 0.9 of them), and none of the four olives appears on him. The soldiers' patrol cap and olive against his backwards pink cap and purple settle it at a glance. #222034 is not counted as olive: it is the line of most ramps and of his cap's band.

### D4. Papo's flask hangs at his left hip
Decided: `item_flask_papo` is 4×5 pixels with its outline: a dark cap (#595652) over a metal body (#cbdbfc highlight column, #9badb7, #847e87) in a black ring. From the front it hangs at x 17–20 of rows 23–27, over the right edge of his shorts and just under his hand's row. From behind it is the mirror (x 11–14). In profile it is on the near hip (x 12–15). Facing left is the mirror of facing right, as for every part. Previews at ×3 and ×9 settled the place:
- under the hand, outside the shorts, it read as a glove or a long arm;
- lower down it read as a grey leg;
- nearer the middle it read as a buckle.

A pale flask read as skin, and a brown cork merged with his hand, so the cap is dark grey.

### D5. It rides the belt
Decided: drawn like a head. Frame 0 per facing, and each walk frame is frame 0 raised by the body's bob (0, −1, −1, 0, −1, −1), because the belt rises on the same frames as the shoulders (checked on the tee and the uniform). The crouch keeps its top rows at the lowered hip, swimming keeps it at the hip (under the water line, as the waist is), and lying turns it with the body, so it shows in every pose with no hand art. Rejected: following the hand. The hand swings differently in each frame, and a flask held in hand needs a drawing per frame.

### D6. The tool, not a hand file
Decided: `companions.py` accepts `item_…` part ids and gains a `recolours` list (`id`, `from`, `over`, `map`). A recolour reads the tracked source sheet and swaps each mapped colour, keeping all the others (the black rim). It refuses:
- an id that is not `outfit_…`, and a source that is not another built outfit;
- a map key that is not a colour of the source, a value off the master palette, and a colour mapped to itself;
- an empty map, and a result that breaks the pose invariant over its body.

The last check catches a mapped colour that was an open edge's outline colour: the black rim turned white is refused. Everything is built before anything is written, and two runs write the same bytes. Rejected: a recolour in `remap.py`, which works on one PNG with no pose invariant and no rebuild test.

### D7. Ids
Decided: `outfit_tracksuit` names a garment, not a person, like `outfit_uniform`. The flask is his own dented flask, so it is `item_flask_papo`, like his head (`hair_papo`). The layer comes from the id's prefix (tested in `test_look_parts.gd`). No player or other NPC look may name either (tested).

### D8. Drawing only, on every peer, solo first
Decided: no rule, meter, message or sync changes. Each peer composes the same look from the same files. The standing figure, the talk panel's portrait, the companion body and the crossing's seated and swimming frames all come from the one composed look. The solo cases run through the real shell with one offline player.

## Reference games

`reference/` is cloned in the main checkout. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon:** `HeroSprite.updateArmor` and `tiers()` (sprites/HeroSprite.java) pick the hero's film from the armour worn, so what the figure wears is data. Borrowed: clothes chosen by data. Rejected: a sheet per outfit. Ours shares the uniform's cut and changes only its colours.
- **DCSS:** `mcache_ghost::mcache_ghost` (tilemcache.cc) dresses a player ghost's doll from what it was. Its body armour comes from its AC (robe, leather, scale, chain, plate), and a weapon goes in `TILEP_PART_HAND1` from its best skill. `pack_doll_buf` (tiledoll.cc) draws the doll's parts in a fixed order. Borrowed: clothes and a carried thing as parts of a layered figure, drawn back to front. `mcache_monster::get_weapon_offset` (tilemcache.cc) gives each monster tile its own offset for the wielded weapon. Rejected: our flask hangs from the belt and follows the body's bob, one rule for every frame.
- **Brogue CE:** `monsterDetails` (src/brogue/Monsters.c) says that a monster "has" its carried item, in the sidebar text only. Rejected: told in words alone. Papo's need is his flask, so his figure carries it.
- **Don't Starve Together:** wiki page *Skins* (our notes in `docs/REFERENCE_DST.md`, account section): clothing slots change only how a character looks. Borrowed: clothes are drawing only, with no stats. No art, names, numbers or text from DST.

## Risks / Trade-offs

- The tracksuit inherits any future change to the uniform's sheet. The drift test (`RecolourTest`) fails first and names the part.
- At ×1 the flask is a grey speck at his hip. It reads at ×3, the game's scale at 1080p; below that, his head still tells him apart.
- The item layer is drawn over everything, so a future item that crosses the hands' swing would cover them in some frames. The flask sits under the hands' lowest row in every walk frame (tested).
