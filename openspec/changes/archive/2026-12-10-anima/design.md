# Design: anima

## Decisions

- **D1 The rule is one host-side class.** `Anima` (`game/scripts/animo/anima.gd`) holds the three acts, the checks and the per-peer times. `answer(session, peer, act, at, now_s)` returns what to draw, or nothing: the asker's body must be dead; a living player in play (not dead, not waiting on the shore) must stand within `reach_tiles` of the spot; the act's cooldown and the gap must have run out. Only an ask that did something starts its cooldown.
- **D2 The wire goes through the session.** `CoopSession.ask_anima` sends `request_anima(act, at)` to the host (`any_peer`, rate limited by the session's ordinary request limit); the host answers every peer with `show_anima(peer, act, at, to)` (`authority`), which emits `anima_shown`. The session is at the same path on every peer on an island and at sea, so nothing depends on an island keeper. A client cannot send `show_anima`.
- **D3 Warn.** `threat_near` looks at the session's creatures: a `HOSTILE` disposition or a patrol, within the radius of the spot. `to` is the threat's position, so the gust is drawn blowing from it. Crossing beats (rocks, fins) are not creatures and are not warned of; the lookout is the living's job there.
- **D4 Nudge.** `loose_item_near` picks the pick-up; `nudged_spot` moves it `nudge_px` toward the nearest living teammate and reads that teammate's terrain: water or ground nobody walks on leaves it where it is, as does an item already at their feet. The host lays the pick-up again at the new spot with `spawn_pickup` and frees the old one, because pick-ups are spawned with their place and never synced after: this way every client and every later joiner has it where the host has it. What a tool has left is carried over.
- **D5 The view.** `AnimaView` (`game/scenes/ui/anima_view.gd`) is a drawing node under the session, made on first use, listening to `anima_shown`: ring, gust, puff, each fading over `mark_s`. It also draws the local dead player's own cursor, which is never sent.
- **D6 The keys.** `AnimaControl` (`game/scenes/ui/anima_control.gd`) is added by `RunHud.bind` in co-op only. It is active only while the local body is dead and `SpectateView` is watching (waiting on the shore is not being dead). It reuses `interact`, `use_item` and `give_item`, which mean nothing to a dead player, so no input action is added. The cooldowns are the host's alone: the hint does not count them down.

## Reference games

- **Don't Starve Together** (wiki pages *Ghost Characters* and *Death*; our notes in `docs/REFERENCE_DST.md`, "Ghost form and haunting"; the DST study's "Ánima" row). Borrowed, in our own words: the dead stay in the world as a presence that can touch it a little, on a cooldown. Rejected: effects that can backfire or scare creatures onto the living, the ghost draining the living's morale (luto already carries the weight of a death), free flight over the whole map (ours stays by a living teammate), revival by haunting, and its numbers.
- **Shattered Pixel Dungeon**, **Brogue CE**, **DCSS**: single-character games; a dead hero does nothing. Nothing borrowed. `reference/` is not cloned in this checkout, so nothing was read.

## Risks

- Two dead players can each point every 6 s; the marks are faint and short, and each player has their own cooldown.
- A nudge frees and respawns a pick-up, so its node name changes; nothing keeps pick-ups by name across frames except the interaction in progress, which a living player would have to be holding on that very item.
- The warn cue has no sound yet.
