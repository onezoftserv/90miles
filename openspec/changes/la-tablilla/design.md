# Design: la-tablilla

## Context

- Companions are drawn as one still: `NpcLookData.frame_of(id)`, the composed `idle_down` frame 0, on a `Sprite2D` named `Sprite` (`centered = false`, offset (-16, -27)). The body flips it when facing left and turns it on its side, greyed, when dead. The standing NPC figure (`NpcBody`) uses the same frame and the same sprite settings.
- `CompanionBody.statuses` (status ids) is already in its `MultiplayerSynchronizer` config, so every client holds the host's statuses. The host sets them from the keeper's `CompanionState` (`show_state`).
- Dayana's `tobillo` (`dayana.tres`): walk ×0.5, carried on crossings, cured by aloe and cloth. It is in `initial_status_ids`, so she has it from the moment she joins.
- In her standing frame her legs are the two 2-pixel columns x 13–14 and x 17–18 of rows 28–29, under olive shorts (rows 25–27), with the black outline at x 12 and x 19.

## Decisions

### D1. An overlay frame per status, as data
`CompanionStatusData.overlay: Texture2D` is a 32×32 frame of the same layout as the standing frame, transparent except what the status adds. Rejected: a second composed look per status. It would need the composer to know statuses, and a status that only adds a few pixels would duplicate the whole figure.

### D2. Children of the figure's sprite
`StatusOverlays.draw(sprite, statuses, active)` keeps one `Sprite2D` child per status that has an overlay, named `Status_<id>`, with the sprite's filter, `centered` and offset, visible while the id is active. Being children, they turn and grey with the figure for free; `flip_h` does not carry to children, so it is copied on every draw, and the body draws again when it turns. A child made once is kept and hidden, not freed, when the status ends.

### D3. Redrawn from the synced statuses
`CompanionBody.statuses` gets a setter that draws, so the host (through `show_state`) and every client (through the synchronizer) redraw on the same change, with no new message. `_ready` draws too, for a body that had its statuses before it entered the tree.

### D4. Her standing figure shows it too
`NpcBody` draws the initial statuses of the NPC's companion data. She is found splinting her own ankle (her description and her libreta say so), so the player sees the splint before she joins, and the same figure after.

### D5. The splint
A driftwood slat (#c08a5a) replaces her outline at x 12 of rows 26–29, with a new black edge at x 11 and below it at row 30; a white rag (#ffffff over #cbdbfc) wraps x 13–14 of rows 28–29. It draws 13 pixels. It sits on her right leg (the image's left) and flips with the figure.

### D6. A recipe, like her head
`tools/art/companions.py` gains an `overlays` list: each entry has an `id`, a `legend` of master palette colours and up to 32 rows of 32 characters. It is written to `assets/art/characters/status/<id>.png`. The checks are the head's: colours in the master palette, every legend key drawn, rows the right width, the same bytes twice, nothing written when an entry is refused.

## Reference games

- **Shattered Pixel Dungeon:** `CharSprite.add(State)` and `processStateAddition` (sprites/CharSprite.java) give a sprite a visual state while a buff holds (a burning emitter, levitation) and take it off with the buff. Borrowed: the figure follows a state kept elsewhere, added and removed with it. Rejected: particles; at 16×28 a few drawn pixels read better than an emitter.
- **DCSS:** `DungeonCellBuffer::pack_foreground` (tiledgnbuf.cc) draws `TILEI_TRAP_NET` over a monster's tile while it is caught in a net (`TILE_FLAG_NET`). Borrowed: an overlay drawn over the actor's own tile while the condition holds, with no sheet per state.
- **Brogue CE:** statuses read through the sidebar and colour flashes (no sprites to dress). Rejected: tinting her figure, which would read as night or a mood, not an injury.
- **DST:** wiki page *Wolfgang*: his look changes with his form. Borrowed: a condition shown on the body itself. No art, names or numbers from DST.

## Risks / Trade-offs

- The overlay is fitted to the standing frame. A pose drawn from other cells (seated on deck, swimming) does not show it (out of scope), and neither does the talk panel's portrait, which stays her plain standing frame.
- A future companion with two statuses that both draw would stack them in the order of its data; each is its own child, so they never replace each other.
