## Context

The rules' ground turns at once, by cells. What is drawn follows it by a line that the shader cuts pixel by pixel, from a height that goes evenly between the middles of the cells and is bent a little. The host takes what lay there four seconds after the turn.

## Reference games

- **DCSS** (`source/dgn-shoals.cc`: `_shoals_apply_tide_at`, `dgn_height_at`): each place of the Shoals has a height, and the tide is compared with that of the very place it is asked about. Borrowed: one height, asked where the thing lies. Rejected: going by whole cells, since here the edge is seen crossing them.
- **Brogue CE** (`src/brogue/Items.c`: `updateFloorItems`, `T_MOVES_ITEMS`): what lies in deep water is moved cell by cell, in sight. Borrowed: what the water does with a thing is seen, so nobody gets at one that the water already hides. Rejected: the drifting.
- **Shattered Pixel Dungeon** has no tide and no wind that carries.
- **Don't Starve Together** (wiki, "Ghost Characters"; `docs/REFERENCE_DST.md`, "Ghost form and haunting"): the dead can move and touch things in the world of the living. Borrowed already: the nudge. Here it stops at the water.

## Decisions

- **D1. The same height as the shader's.** `TideCreep.height_at(point)` works out what `tide_creep.gdshader` does, bend and all, from the bytes that the shader is given. A thing goes once none of the ground under it is drawn dry: its own point, and `LIES_PX` to each side of it (`LIES_ON`). Rejected: the height of its own point and a fixed distance more. Where two cells of one ring lie side by side the ground is level, the edge crosses them at once, and a thing lay on the sea for longer than it should; the film showed it. On the way out nothing changes, since the storm's finds lie in the middle of their cells.
- **D2. What flies is not in the sea.** `TideTakes` leaves a thing alone until it has come down (`WorldItem.fly_left_s`), which also covers the time before the swing that throws it. It is then taken by the next step.
- **D3. The host's word for the dead.** A crab's press and a nudge are done by the host, which asks what it draws itself (`WorldItem.under_sea`). Two screens' edges are not on the same pixel, so a guest who is a crab may press for a thing that is still dry on their screen and get nothing, for a moment. Rejected: letting them have it, since the others would see a rope come out of the water. A living guest's press stays as it is (`la-mar-llega-primero`, D2): they stand there, and theirs is one press at the water's side.
- **D4. Only the last ring takes.** A client that comes in as a ring goes under finds all the rings risen at once. The host took from the earlier ones long ago, and what lies there now was set down in the shallows. So a client marks only what lies on the ring that is rising.
- **D5. The wind is counted by the time that is drawn.** Godot gives a frame at most eight steps of its own time, 0.13 s, however long the machine stopped. A figure that comes over the network is drawn by the clock and goes on by all of it. `NetMotion.gone_s` counts the host's time that a figure was drawn through, `PlayerNet` adds the steps that the host runs through after a cut, and `WindStance` takes the longer of that and the frame. More than two tiles in one frame is a jump and is left to look like one, as everywhere (`Facing.TELEPORT_TILES`), but what the wind had of it is settled there: the debt was paid off by the friend's own steps after it, and one who walked stood for half a second. Rejected: the machine's clock, which is wrong for one's own player, who goes by the frame; and a wider doubt about what a walk is, for then a friend who walks slowly slides.

## Not changed

- What others take from the ground: the gulls, an inspector, those who live by the beach. They do not ask what is drawn over it. A gull goes for food, and no find of the storm is food, so it is a matter of the four seconds before the host takes what the sea reached.
- A thing set down in the shallows lies there as before, whole and lit. The sea takes only what it reaches.
