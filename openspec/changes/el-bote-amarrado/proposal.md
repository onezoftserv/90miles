# Proposal: el-bote-amarrado

## Why

`docs/ISLANDS.md` §7 (the storm key) lists the escape routes as: "Raft (rebuilt after the storm), tarp sail (the post-hurricane wind is perfect), the family's boat if you helped them tie it down". `el-ciclon` built the storm key, its hurricane and the raft's tie, and left the boat in `TASKS.md`: "Follow-ups: the family's bed and their boat (tie it down, take it); digging in with an oar". Rosita already says that every September the family ties everything down and waits. Today the key offers the raft and the sail, and Papo's launch on half the keys. Nothing there rewards a party that listens to the family, and nothing of theirs is at stake in the storm.

This change builds the boat. The bed is a change of its own (it changes how rest works), and digging in with an oar already works: `el-ciclon`'s pit shelters, and the shovel oar digs the same pit. This change adds the test that pins it.

## What Changes

- **The family's boat** (`routes/bote_familia.tres`): Rosita's husband's fishing boat, moored on the shore water nearest the family's house. It is a carrier like Papo's launch or the keeper's rowboat. It shows at any hour, and a player within 12 tiles finds it. Every standard storm key offers it, beside the raft and the sail. Papo's launch still comes on half the keys. The half-built hotel does not offer it: the family is not there.
- **Tie it down**: while the hurricane is warned, a player holds "Amarrar el bote" for 8 s beside the boat, with nothing in hand and nothing spent, because the family has the rope. The tie closes when the raft's does, 2 s before the storm comes in. Once the boat is tied, the host sets the run flag `bote_familia_amarrado` and every player reads: "Amarraron el bote de la familia. Cuando pase el ciclón, el marido de Rosita los saca de aquí."
- **Or lose it**: when the hurricane comes in and the boat is not tied, it is gone for everyone. The host sets `bote_familia_perdido` and every player reads: "El ciclón se llevó el bote de la familia." No line blames the party.
- **The ride**: a tied boat rides out the storm. The sea stays closed while the storm is warned or blowing, as for every route. Once the storm has passed, "Zarpar en el bote" takes everyone within 6 tiles to the next island. It is a boat of 160 integrity, 50 to 65 s at sea, with sharks, squalls and other threats at half, and nobody thrown off. Rosita's husband brings the boat home, so the party lands without a vessel. The raft stays on the storm key. On the last bar the party builds a raft from someone else's leftovers, the parts `las-noventa-millas` lays for any party that lands with no raft.
- **Rosita** asks for the help and speaks of the boat after the storm. One more line when she greets the party. One more line in her talk while the storm is warned and the boat is still loose. One line after the storm for a tied boat, and one for a lost one.
- **A variant may leave a chain's route out**: `ChainVariantData.absent_route_ids`. The hotel lists the boat, so the hotel's route table and rolls stay as they are.
- **Digging in with an oar**: a solo test digs the pit with the shovel oar on the dune while the storm is warned and sits the storm out unharmed. The `TASKS.md` follow-up is struck.
- **Art**: a sheet of our own for the boat: moored loose, bobbing, and tied with its tarp lashed. Its crossing uses the fishing boat's deck.
- **Run bot**: no rule. It never takes a carrier's route. Storm-key runs before and after this change are measured as the same runs.
- Docs: `docs/ISLANDS.md` (the storm key's "Built as"), `docs/CHARACTERS.md` if it lists Rosita, `docs/ASSETS.md`, `TASKS.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: the family's boat, tying it down against the hurricane, its crossing.
- `island-generation`: the storm key offers the boat. A chain variant may leave a chain's route out. The hotel does not offer the boat.
- `npcs-dialogue`: Rosita asks for help with the boat and speaks of it after the storm.

## Impact

- Data: `routes/bote_familia.tres` is new. `chains/storm_family.tres` gains the boat's row and a route count of 3 to 4, and its hotel variant gains `absent_route_ids`. `dialogue/rosita_talk.tres` gains four lines and two states. `hud_text.tres` gains the prompts and the two flag lines. `survivor_one_liners.tres` gains arrival lines.
- Code: `RouteData.storm_tie` is new. `RouteSighting` offers a storm tie only while the hurricane's ties are open. `IslandRoutes` loses an untied carrier when the storm comes in and sets the flags. `SandbarIsland`'s hurricane hook calls it. `ChainVariantData.absent_route_ids` and `ChainVariants.generating` drop the listed rows.
- Art: `bote_familia.png` (sighting frames) and its `SpriteFrames`, in `sighting_art.tres` `route_frames`.
- Tests: unit tests cover the data, the window and the loss. A solo test plays one player through the shell: tie, storm, ride, land on the bar. A co-op test covers the client's tie, the loss on every peer and a joiner. The oar pit test is new. Storm-key tests that count routes are re-pinned.
- Generation: no island's ground, POIs, finds or draws change. The boat starts at the house the island already stands, so nothing new is placed. The standard storm key's text gains the boat's route line. The hotel's text is unchanged.
