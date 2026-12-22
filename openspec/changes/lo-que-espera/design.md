## Reference games

- **Don't Starve Together** (wiki: Drying Rack): looking at a rack says whether it is drying, done or stopped by rain. Borrowed: each state has its own words. Rejected: an examine button; ours shows by standing beside it.
- **DCSS** and **Shattered Pixel Dungeon** (`Heap`): anything on the map can be looked at for a line. Borrowed: nothing built is mute.
- **Brogue CE** (`describeLocation`): the line describes what lies under the cursor now, not what it is in general. Borrowed: the state, not the manual.

## Decisions

- **`wait_key(by)` on each structure**, a line key or nothing, so a new structure speaks with no change to the prompt.
- **No inert verb.** Making the empty trap usable would take the press from the plank beside it.
- **Read from synced state**: the trap's state, the cups and the still's drip. The sun and the rain are in the climate every peer holds.
- **Solo.** Nothing asks for a teammate; the tests are one player offline.
