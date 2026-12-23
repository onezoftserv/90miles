## Why

After the HUD, menus and fonts pass, one more look at the game as a player opens it: their own saves from an older version, 1080p and full screen, both languages, and everything they meet in the first ten minutes. What looked off:

- The whole screen sometimes opened (about one start in ten on a busy computer) with the picture a third smaller than it should be and black all round it, until the window was switched by hand.
- What somebody says under the open crafting list was cut down the middle by its edge, and so was a notice of two rows at the foot of the screen.
- A run that begins at dawn opened light, went dark and then cleared again.
- A language changed in the middle of a run left the pause menu's levels and the HUD's lines in the old one until something else moved them, and the first pages of the libreta, the quick-chat wheel and the windows of people, trades and boxes for the rest of the run.
- The logbook in Recuerdos listed four runs over an empty half of the page.
- Whoever stood right behind the workbench or a board on the sand vanished behind it, head and all, and so did the wood that lies there.
- All the animals that had not moved yet looked to the right: four rays in a row like a pattern on a cloth.
- The picture of a siesta showed a palm, and in the game a palm gives no shade.
- The raft's site showed the same heap of tubes, drums, planks and a door whatever had been put in it. A board and a rope that wash up on the first island lay inside it, as if they had been.

## What Changes

- The game looks twice a second whether its picture still fits its window, and fits it again when it does not.
- Words said in the world keep clear of the windows open over the run, and a notice of two rows stands lower while one would cut it.
- The first picture of a run is as dark as its clock says; only what changes afterwards comes little by little.
- A language changed during a run reaches the HUD, the sea's own lines, the libreta's card and the pause menu at once, and everybody speaks it from then on. The logbook shows the last seven runs, or as many of them as fit.
- The bench and the plain boards stand behind whoever is on their row or the one behind.
- An animal that has not turned looks left or right by the tile it lies on, the same for everybody.
- Whoever rests in the shade is drawn under a roof.
- The raft's site shows the raft drawn in the sand with a place for each thing it asks for, and in each place what was put in: two tubes, six boards, three ropes. What a party's raft asks for besides lies on top of the first ones, so that an empty place always means that something is missing.
- A find that a drawn island's map puts inside the raft's site is laid beside it, and so is the salt that the dice put there on any island. Maps and seeds do not change.

## Impact

- Specs: `art-pass`, `inventory-hud`, `ui-shell`, `weather-daynight`, `island-generation`, `endings-progression`.
- Code: `run_hud.gd`, `hud_notice.gd`, `inventory_strip.gd`, `interact_prompt.gd`, `speech_bubble.gd`, `pause_menu.gd`, `game_shell.gd`, `recuerdos_screen.gd`, `display_fit.gd`, `run_trail.gd`, `night_darkness.gd`, `structure_look.gd`, `raft_pieces.gd` (new), `decor_art_data.gd`, `decor_look.gd`, `decor_view.gd`, `sandbar_island.gd`, `creature_anim.gd`, `creature_look.gd`, `creature_mood.gd`, `rest_picture.gd`, `rest_overlay.gd`, `rest_keeper.gd`, `island_layout.gd`, `food_spots.gd`, `crossing_hud.gd`, `work_fx.gd`.
- Art: `raft_site.png` redrawn; `raft_site_pieces.png` and `raft_plan.png` new, from `tools/art/rafts.py`; five postcards of "Lo visto" taken again.
- All of it is drawing but the place of a few finds, which every peer works out from the same map. The same with exactly 1 player, offline.
