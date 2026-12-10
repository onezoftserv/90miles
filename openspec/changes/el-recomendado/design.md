# Design: el-recomendado

## Shape

- **Data.** `BackgroundData` gains `needs_win` and `voice_dialogue_id` (a reference to a dialogue file, checked by the content validator). `el_recomendado.tres` sets both, has no skills, two MULTIPLY modifiers (BUILD_SPEED and REPAIR_SPEED 0.85) and a `meter_drain_per_min` of 0.3 thirst, 0.3 hunger, 0.4 energy and 0.3 Ánimo. The existing `Oficio.tick` and `Oficio.work_factor` already apply both shapes; no gameplay script changed for his numbers.
- **The slogans.** `dialogue/recomendado_lemas.tres`: one state per meter-voice key (`thirst_50` … `health_25`, two lines each) and a `quick_chat` state of eight lines in wheel order. `MeterVoices.lines_of(player)` picks the player's own dialogue when `Oficio.voice_of(player)` names one (falling back to the common lines for a key it lacks); `CoopSession.show_quick_chat` asks `Oficio.quick_line` first.
- **The unlock.** `Perfil.won` (section `logros`, written only when true; the file's version is unchanged, an older build ignores the key). `LibretaKeeper.close_run` calls `perfil.keep_win()` when the party landed. `OficioScreen` reads the profile beside its settings file each time it is shown: a background with `needs_win` on a profile without `won` is listed last, marked "(cerrado)", described by one line, and not picked.
- **Net.** A player's background stays between the host and its owner (recetas-de-oficio). Other peers need only the voice: `CoopSession.tell_voice` → `receive_voice` (authority, sender-checked) carries the peer id and the dialogue id when the host sets a background with a voice, and again whenever a peer joins. The receiver keeps it on that body's `Oficio` (`told_voice_id`), or holds it until that body spawns; an id that is no dialogue file is dropped.

## Decisions

1. **The host does not verify the unlock.** The profile is a local file the player can edit; a check on the host would need the client to vouch for itself. The lock is a nudge in the window, not a rule of the simulation.
2. **"Worse at everything" through the two existing manía shapes**, mildly, so no new stat and no change to `SurvivalMeters`. He breaks recetas-de-oficio's "one drawback, not two" on purpose; that test still checks the six.
3. **Slogans replace lines, they never add any.** Same keys, same timing (`MeterVoice`), same bubble. A dialogue that lacks a key falls back to the common line, so a future background can voice only some.
4. **Invented slogans only.** No real slogan, no politician, no quote; they parody the form (duty, plans, assemblies, "se informa") and daily shortages.
5. **Listed last, whatever the name**, so the six keep their places in the window.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study) and general knowledge, in our own words. No code, data, number, name or text is copied from any game.

- **Don't Starve Together**, wiki page *Wes*: a deliberately weaker character who cannot speak normally, picked as a self-imposed challenge. Borrowed: a challenge background whose voice is the joke. Changed: ours speaks, in the wrong register, and is earned by landing once; his numbers are mild rather than punishing. Rejected: balloons or any item of his own.
- **DST**, wiki page *Characters*: some characters are unlocked rather than offered at once. Borrowed: one unlock, by the plainest deed (finish a run).
- **Shattered Pixel Dungeon**: challenges are switched on only after a first win (the challenges option on the hero select). Borrowed: hard mode appears once the player has won.
- **DCSS**: some species and background pairs are flagged as hard picks on the selection screen. Borrowed: the window says "modo difícil" in his skill line before the pick.
- **Brogue CE**: no meta-unlocks at all; the reason there is exactly one here and it changes no number for anyone else.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 4.2).

## Risks

- A player who copies a settings file with `player/background = el_recomendado` plays him without landing. Accepted (decision 1).
- The run bot plays a Pescador; El Recomendado on seed 1 is untested for winnability by the bot. His numbers are mild (about a third of a point a minute per meter), and every win-critical recipe is open to him.
