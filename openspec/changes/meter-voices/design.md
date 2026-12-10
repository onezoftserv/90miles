# Design: meter-voices

## Shape

- `MeterVoiceTuning` (`game/scripts/ui/meter_voice_tuning.gd`, values in `game/resources/meter_voice_tuning.tres`): the steps, the re-arm margin, the two cooldowns, the settle time, how long a line shows and where it wraps.
- `MeterVoice` (`game/scripts/ui/meter_voice.gd`, `RefCounted`): one player's logic. `observe(values, quiet, delta)` returns the key of the line set due now (`thirst_50`) or nothing. No nodes, no random numbers.
- `MeterVoices` (`game/scenes/ui/meter_voices.gd`, a `Node` the run HUD adds in `bind`): each drawn frame, for every player of the session, feeds that player's `MeterVoice` and, when a key is due, picks the line and calls `CoopSession.show_bubble`. Emits `line_spoken(peer_id, key, line_id)`.
- The lines: `game/resources/dialogue/meter_voices.tres`, read through `DeathLines` (which already keeps any dialogue's states by key and picks by seed and count).
- `DialogueData.Kind.METER_VOICES`: one enum value added at the end.
- `RunHud`: creates the node, and tells it to hold while a screen is up.

## Decisions

- **D1. The existing bubble, not a new widget.** `SpeechBubble` already follows the head anchor, stacks over the name tag, the hidden mark and the prompt, and is replaced by the next bubble. The only addition is `MeterVoices.wrap_bubble`, which turns on word wrap at `wrap_px` for these longer lines; the bubble already places itself by its label's height. Quick chat replaces a meter line; a meter line waits for any bubble already over the speaker.
- **D2. Wellness.** One rule for six meters: wellness is the value, or 100 less the value for Calor. The steps (50, 25) are data.
- **D3. Hysteresis by a said flag.** Each meter and step has one flag. Below the step and not said: due. Said: stays said until wellness is at or above step + `rearm_margin`. A said lower step marks the higher steps of that meter said too.
- **D4. Two cooldowns, and waiting instead of dropping.** `cooldown_s` between any two lines of one player; `repeat_s` for the same step. A due step that cannot be said yet stays due and is said later if the wellness is still below the step. Dropping it would lose the more urgent 25 line right after a 50 line. Where several are due: lowest step, then least wellness.
- **D5. Settle.** For `settle_s` after a player is first watched (or reset by death), steps already below are marked said without a line, so a joiner's replicated values arriving a frame late do not make everyone speak at once.
- **D6. Local on every peer.** Drawing only. It reads `SurvivalMeters` values that are already replicated and adds no signal to that component. The cost is that peers are not guaranteed to agree to the frame (see proposal, call 2).
- **D7. The pick.** `DeathLines.line_for(key, run seed + look slot, n)`, n the count of earlier sayings of that key by that player on this peer. In turn, so never twice running with 2 or more variants.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Quotes* and a character's *Quotes* page (read only for how lines are structured): characters comment, in their own voice, when a need becomes pressing, and each character has their own wording for the same event. Borrowed: a line tied to a meter event, several variants, voice over information. Rejected: one set per character (we have one voice for v1; per-background sets can come later as more states in the same file), and every one of its lines: ours are written from scratch in Cuban Spanish.
  - *Hunger*, *Sanity*, *Health*: needs with stages that change what the player sees. Borrowed: two steps before the bottom. Rejected: their stage values; ours are 50 and 25 for every meter, from the owner's brief.
  - From the project's study (row "La señora que regaña"; no wiki page read for it): the hermit character who complains about what you have not fixed (the study's "La señora que regaña"): hints delivered as scolding. Borrowed: the tone, folded into the player's own lines as what the neighbour would say. Rejected here: the NPC herself.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: all three put a one-line message in the log when the hero becomes hungry or badly hurt, once per stage [unverified: from memory, not read]; the project's documents record no file or function for it and the sources are not here to check, so nothing specific is borrowed or rejected. Reading their hunger-stage messages for how they avoid repeats is an open task (tasks.md 4.2).

## Risks

- A line can cover a sign's or a teammate's bubble for 4 s; quick chat always wins over it.
- Long lines over a player at the screen's edge can run off the view. The local player is always near the centre; a teammate's bubble at the edge can clip, as their quick chat does.
- Energy lines may still feel frequent while sprinting a lot; `repeat_s` is the knob.
