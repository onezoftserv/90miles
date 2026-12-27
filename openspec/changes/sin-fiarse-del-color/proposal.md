# Proposal: sin-fiarse-del-color

## Why
One player in twelve or so cannot tell some colours. The store page says that our marks "always differ in shape, not only in colour" (`docs/release/form.md`). We looked at every screen, on land, at sea and in the menus, as somebody sees it who has no red, no green or no blue. Most of it holds. These did not:

- **The poison.** The green fruit is always the manchineel, which can kill. Without green, it and the orange fruit were one picture, with not a pixel clearly apart: the one plant rule the game teaches could not be followed.
- **Two berries, two leaves, and a crab.** The purple and the dark berry were one picture without red, and the broad leaf and the shiny one were nearly one to everybody but whoever sees no blue. The roasted crab was the raw one in another red, with nothing of the fire on it.
- **The map.** Brush hides whoever crouches in it, sand does not, and both were one colour without green. So were the dry ground inside the mangrove and the roots round it, and nobody at all could tell a cliff, where one falls, from flat rock.
- **The arrows at the edge of the view.** The raft's and a friend's are one shape in two colours, and so are a friend on their feet and a fallen one with "Reducir destellos" on.
- **Health that is about to go.** The part that a bleeding wound will still take was dark red beside the dark empty end of the bar: it looked gone already.
- **Empty or full.** The lookout's place at the bow, the steps of a landing squad, the drone that has seen the wave, the porch whose keeper has seen you: each said it by a colour.
- **The chosen button on paper.** Its yellow ring lies on sand-coloured paper.

## What Changes
- The orange fruit has ribs, the dark berries a pale crown, the broad leaf its veins, and a roasted crab the bars of the grill.
- The map draws the brush with dots, trees with little crowns and a cliff with strokes, as paper charts do. Each friend's mark has a shape besides the colour: square, disc, diamond, triangle, by their place in the party.
- The raft's arrow carries the raft's little picture, and the arrow to a roof or to another way off the flag of the goal's row. With "Reducir destellos" on, when nothing blinks, a fallen friend's arrow stays large for as long as they are down.
- The part of Salud that is going is hollow: the fill's own rows run on over it and under it.
- Hollow means empty and whole means full: the lookout's place and the steps of a landing, whose marks also grow. The drone blinks one lamp while it looks and keeps two lit once it has seen the wave. The porch's light has a second ring while its keeper is about to call.
- The chosen button's ring has a dark line round it, and the libreta's notes have that ring too. The empty cells of a volume are hollow.
- In the libreta the island sailed to has a tick and the others a dot, as its notes do.
- `tools/art/sights.py` draws any picture or screenshot as each of the three kinds of sight sees it, and a test holds that no two things of the bag are one picture to anybody.

## Impact
- Specs: `ui-shell`, `art-pass`, `survival-meters`, `coop-networking`, `crossing`, `guardacostas-stealth`, `island-generation`, `npcs-dialogue`.
- Code: `map_page.gd`, `map_tuning.gd`, `finger_map.gd`, `meter_bar.gd`, `patrol_horizon.gd`, `site_arrow.gd`, `aparecidos_view.gd`, `teammate_pointers.gd`, `libreta_page.gd`, `level_bar.gd`, `menu_look.gd`, `crossing_hazards.gd`, `drone_view.gd`, `comite_post.gd`. Pictures: four of the bag, seven of the map, the focus ring.
- No setting, nothing sent, no save changed, no difficulty number touched. With exactly 1 player, offline, all of it is the same.
