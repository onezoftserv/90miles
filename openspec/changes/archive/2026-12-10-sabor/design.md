# Design: sabor

## Shape

- **Data.** `SaborTuning` (`game/resources/sabor_tuning.tres`, script in `game/scripts/sabor/`): the skill that carries the meter (the Músico's Ánimo skill), the meter's top, the work radius, the two fill rates, the idle grace and decay, the noise sources that are an instrument, the sync cadence, the mark's sizes and colours, and the `SaborSong` rows (id, style name and call in es and en, threshold, seconds, radius, Ánimo and energy a second, work factor). The scripts hold no numbers.
- **`Sabor`** (`game/scripts/sabor/sabor.gd`), a child of every player's `Oficio`, made on every peer so the state has the same home everywhere. It acts only for a background with the tuning's skill. On the host each physics step: fill or decay, the playing song's gifts, the word to the other peers.
- **Work is read, not reported.** `Sabor.is_working(player)` is `Crafter.is_crafting()` (a bench craft, a build site, a mend) or a held paddle on the crossing under way (found among the session's children by what it holds, not by class: the crossing's script loads the player's). No other script tells Sabor anything.
- **Playing.** The maracas' NOISE effect now carries `ref_id = &"maracas"`, which the world event bus passes on as the noise's source. The Músico's Sabor listens to the session's bus (host only, as the bus is) and takes a noise at his own position from a listed source as "he played". No new effect kind, no new intent: the item use is already host-checked. Anyone else's maracas are a noise and nothing more.
- **Work speed.** `Oficio.work_factor` is multiplied by `Sabor.work_boost(worker)`, the best work factor of the songs that worker hears; `Crafter.recipe_time` already divides by it, so the bench, sites and mends follow with no change of their own.
- **Net.** One message through the session (`CoopSession.tell_sabor` → `receive_sabor`, authority only, sender-checked): the Músico's peer id, the meter, the song id and its seconds left, sent when the song changes, when the meter moved 2 points (at most once a second) and every 5 s while anything is held, so a late joiner catches up. Receivers validate (finite numbers, a song the data has) and only draw. The session's path exists on both peers for the whole connection; the host step checks the peer is still connected before asking who is the server.
- **Drawing.** `SaborMark`, a child of the Músico's body made on his own peer only: three pips under his feet, each filling as the meter climbs to its song, all in the playing colour during a song. The call is the session's speech bubble, on every peer.

## Decisions

1. **The best open song plays; no picker.** One press, no new input or window. The choice the player has is when: play the son now or keep working toward the bolero.
2. **Songs are cumulative in data, not in code.** The guaguancó's row also holds some Ánimo, the bolero's holds all three. Tuning one song never needs a script edit.
3. **A mark in the world, not a HUD window.** The run HUD's rows are shared by many changes; three pips under his own feet are small, never collide with another window and are drawn only where `local_player` and the body's authority agree.
4. **No tune.** There is no music cue for a style in the sound bank and none was generated; the maracas keep their own sound. The call bubble is the feedback. A cue per song can be added as data later.
5. **Own work counts in co-op too**, at the own-work rate, so the solo rule is not a special case.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study) and general knowledge of their structure, in our own words. No code, data table, number, name or text is copied from any game.

- **Don't Starve Together**, wiki pages *Wigfrid* and *Battle Songs*: a performer's meter is charged by what the party is doing (there, fighting), its tiers open more songs, and a song is an aura over nearby allies for a while. Borrowed: a meter charged by the party's activity, tiers, timed party auras. Changed: ours is charged by shared work, not combat (this game has almost no fighting), the songs are played one at a time and spend the meter, and they are played with an item the Músico already crafts. Rejected: a crafted item per song and songs that taunt or scare creatures.
- **DST**, wiki page *Sanity*: company and comforts as slow auras. That is already `animo-auras`; a song is deliberately not an aura row, because it is earned and timed.
- **Shattered Pixel Dungeon**: class abilities that charge from play and are spent in one press (the hero's armour ability charge). Borrowed: spend-on-use with the cost equal to the tier. Rejected: a cooldown clock that fills by itself.
- **DCSS**: invocations paid from a pool the god refills for approved conduct. Borrowed: the pool fills from behaviour the design wants (working together, near each other).
- **Brogue CE**: allies that empower those near them. Borrowed: reach by distance, no targeting.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 4.2).

## Risks

- `Crafter.is_crafting()` is true for a bench craft that costs no energy, so a teammate waiting at the bench fills the meter. Mild, and it still needs someone to stand there.
- The guaguancó cancels the Músico's own manía (0.8 × 1.25) and makes a Mecánico mend 2.5× as fast. Tune `work_factor` after playing.
- The run bot plays a Pescador and never plays a song; seed 1 is unchanged.
