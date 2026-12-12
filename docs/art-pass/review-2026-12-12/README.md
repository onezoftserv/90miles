# Art review, 2026-12-12

The owner asked for "a full pass on all the art to see what dosnt looks good or can be improved". This is the ranked list, worst first, with what was done about each.

## How it was captured

Main at 81d3848, Godot 4.7.2 under Xvfb (`--rendering-driver opengl3`), every existing capture scene under `game/tests/manual/` (creatures, looks, terrain, shore, journey, menus, game feel, la travesía HUD, recuerdos, crossing, patrol, squad, inventory HUD, HUD clarity, firelight, la captura, crossing gameplay) plus a new gallery, `tests/manual/capture_art_review.tscn`: every creature in its states and every object that draws itself, staged on the real sandbar's beach and sea at zoom 4, with a label file so the same script frames "before" and "after". Item icons were laid out on one contact sheet. The full shot set is in the project files under `art-review/` (`before/`, `after/` and the before/after sheets).

## Ranked findings

1. **Seven creatures drawn from rectangles.** The hutía, the stray dog, the tied dog, the gull colony, the moray, the man o' war and the picúas were grey and brown boxes beside a hand-pixelled crab, gull and players. *Fixed in art-bestiario* (hand-drawn frames for all seven; sleeping and stirred poses).
2. **El Tigre wore the reef shark's frames.** The island-5 boss looked exactly like an ordinary shark, though its lines speak of a bigger fin, one eye and a trap float in its tail. *Fixed in art-bestiario* (48×24 frames: striped bitten fin, tail tip, float on a rope, a strike with the head out).
3. **About seventeen world objects drawn as flat rectangles with no outline**: the cay's shrine, the raft wreck set piece, the stones, the buried cache, the nasa, the drying rack, the open bundle, the pot on the fire, the secret cay's chest, the domino box, the comité post, the bottle wreck, the manual stand and pages, the cave crevice, the rite flowers and the promise candle. They read as debug boxes next to the outlined tiles. *Fixed in art-objetos* (fifteen hand-drawn sheets, one frame per look: the trap's five states, the rack and the bundle with a piece per item, the pot's broth levels, the shrine, wreck and cairn, the chest and domino box shut and open, the comité porch dark and lit, and the small finds).
4. **Raft fittings drawn as item icons.** The toldo is the tarp icon, the defensas two inner tubes, the clavazón two nails icons; the sail is a code polygon. TASKS.md already lists real art for them. *Fixed in art-balsa* (a fittings sheet: the toldo's tarp on sticks, tube fenders, nailed planks, the lashed drum and the stuffed tube; the sail is the blue tarp square on a yard, set, furled and ripped).
5. **The title screen** is a plain banded sunset with the name in the UI font and no raft. *Fixed in art-balsa* (a raft under its sail with two people aboard, silhouetted on the sun's glitter and bobbing).
6. **Weak item icons**: salt (a white triangle), the net (reads as a tent), the outboard motor (reads as a stool), fins and sandals (dark rectangles), the conch horn, unripe sea grapes (a tiny blob), raw and cooked hutía (sausages). *Fixed in art-balsa* (all nine redrawn by hand, and the ripe sea grapes redrawn to match the new green bunch).
7. **Belongs to other threads**: the reef brush is a grid of identical round bushes and big island interiors are flat (the island-ground thread); the dolphin pod reads as grey lumps (done in pod-a-nado). Not redrawn here, to avoid two threads drawing the same art.

Looked good, no action: the player looks and swimmers, the crab, the gull, the shark fin, the cutter and patrol boat, the soldiers, firelight and the searchlight, Rodríguez's portrait, the HUD and the libreta page.

## Creatures, before and after

![creatures before and after](creatures_before_after.png)

## World objects, before and after

The gallery's fallback floor hid every object that lies flat on the sand (z −1: the cache, the manual, the crevice, the flowers, the candle), so the first "before" shots missed them; these were taken again from main with the floor beneath them.

![world objects before and after](objects_before_after.png)

## Raft, title screen and icons, before and after

Framed by `tests/manual/capture_art_balsa.tscn` on `origin/main` and on the art-balsa branch: the title screen, the sandbar's raft beached with every fitting, and the raft at sea with its sail set, furled and ripped; then the redrawn icons at 6x.

![raft, title and icons before and after](balsa_before_after.png)
