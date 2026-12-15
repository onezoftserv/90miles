# Proposal: la-balsa-en-la-sala

## Why

`docs/ISLANDS.md` set piece 16, *La balsa en la sala*: "Village cay, 60%, once per run, island 2+. A finished raft fills a fishermen's house and will not fit the door. Take it apart (3 tubes, 2 rope, 2 driftwood), knock the wall down (everything, but noise 20 tiles and a 40% patrol alert: somebody reports you even on an empty cay) or take it out the window on its edge (everything, quiet, morale +5 to the party; needs a Mecánico or 2 players within 5 tiles)". `docs/LORE.md` §5 keeps it as inspiration only (no names, date or place). The fishing village (`el-caserio`) left it for later, and it is the first set piece that asks the party to choose: `SetPieceData` has carried `choices` since the data model was written, but nothing places a set piece with choices or lets a player pick one. This change builds that once, as data, and the living-room raft on it.

## What Changes

- **Set pieces with choices on a drawn island.** A hand-drawn layout names the cell of each set piece it may hold (`IslandLayoutData.set_piece_cells`). Every peer places the piece's site on that cell when its roll holds: the piece's `chance`, rolled from the run seed and the island's number in the journey (the same on every peer, no message), never at run seed 0 (the island as drawn), never before its `min_island`, and, once a choice was taken this run, standing as that choice left it.
- **The set-piece panel.** A press at a site opens a panel on that player's HUD: the piece's name and words, then one row per choice, a row whose needs do not hold dimmed. A pick is an ask to the host, which takes it only from a player who can act within 3 tiles of the site, for an open piece, for a choice whose needs hold for them (read with the players within the piece's party radius as the party). The host applies the choice and every peer sees the piece as it left it, with the choice's line.
- **What a choice does.** Its effects, rolled as an item's are (roll groups): items given to a place lie at the site; `ALERT_PATROL` reports the party (the informer's means: the boats that are away come now, an island with none gets its patrol rule's boats); a new `LAY_VESSEL` lays a whole vessel at the island's build site (its unbuilt site becomes that vessel with the fitting the effect names, at full integrity, its deposits laid back beside it), or, with a vessel there already or no site, lays its inputs and the fitting's at the site; every other effect goes to the effect applier with the picker as the actor.
- **La balsa en la sala** (`set_pieces/balsa_en_la_sala.tres`): in the village's middle house, at its door, on 60% of runs that draw the village. The raft is a padded raft (the raft and the rubber padding: 6 driftwood, 3 tubes, 4 rope). *Desarmarla*: 3 tubes, 2 rope and 2 driftwood at the door, quiet. *Tumbar la pared*: the raft whole, a noise of 20 tiles, and 40% of the time someone reports the party. *Por la ventana, de canto*: the raft whole, quiet, +5 morale to each player within 5 tiles; it needs a Mecánico among them or two players. The house is drawn with the raft jammed in its door, then with its front wall down after the wall, and as before after the other two.
- New data fields: `ChoiceData.needs`, `refusal_es/en`, `outcome_es/en`; `SetPieceData.party_radius_tiles`; `EffectData.Kind.LAY_VESSEL` (appended).
- Two house drawings kitbashed from the fisherman's house; the docs' rows; TASKS.md.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: set pieces on a drawn island (cells, roll, once per run); the living-room raft in the village.
- `ui-shell`: the set-piece panel.
- `escape-routes`: a vessel laid whole by a set piece.
- `guardacostas-stealth`: a set piece that reports the party.
- `coop-networking`: set pieces on every peer.
- `content-data`: set-piece choices as data.
- `art-pass`: the living-room raft's house.

## Impact

- Data: `set_pieces/balsa_en_la_sala.tres` (new), `islands/variants/coast_cay_caserio.tres` (its cell), the house drawings and the piece's look scene.
- Code: `IslandLayoutData`, `SetPieceData`, `ChoiceData`, `EffectData` (fields); `SetPieceSite` (new structure; a joiner hears its state on `CoopSession.join_state_sent`), `SetPieceSites` (roll, pins), `SetPiecePanel` (new HUD panel) and `SetPieceRows` (its rows, pure, shared with the content check), `SetPieceLook` (house look); `VesselLay` (a whole vessel or its parts); `SandbarIsland` (places the sites over their houses), `InteractPrompt` and `RunHud` (open the panel), `InformerKeeper` (the patrol call shared), `BuildSite` and `Raft` (a whole vessel), `ContentValidator` (the new fields); the run bot's table (`--set-piece`, a `RUNBOT set_pieces` line).
- Tests: data, roll and placement, each choice on the host, the panel solo through the shell, host and clients, a joiner; the GUT hook holds every set piece off unless a test pins it, so suites that land on the village meet its houses as drawn.
- Docs: `docs/ISLANDS.md`, `docs/LORE.md` (status table), `TASKS.md`.
