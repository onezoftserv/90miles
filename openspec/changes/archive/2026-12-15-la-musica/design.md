# Design: la-musica

## Decisions (each with its reason)

- **D1 Written in-house and generated.** TASKS.md said "CC-BY or commissioned". The project takes only original or CC0 sound, freesound is blocked from the cloud threads, and a commission needs money and time. A small generator beside `sfx.py` keeps every note in git as text, re-renders the same bytes every time, and lets any thread change a bar. The cost is a synthetic sound; the Karplus-Strong pluck gets close enough to a tres and a guitar for a 640×360 game.
- **D2 Styles, not quotes.** Each piece is newly written in a Cuban style (son montuno over son clave 2-3 with a tres guajeo and anticipated bass; guaguancó over rumba clave with conga and cata; bolero with guitar arpeggios and flute). No melody, lyric or arrangement is taken from any record.
- **D3 Loops, 32 beats each.** Every piece is exactly its beats long and its tails wrap onto its start, so it loops with no seam. All notes sound 10 ms late so the seam never lands on a downbeat's attack (`LEAD_S`). Pieces run 17 to 29 s.
- **D4 A song is heard only by its listeners.** `SaborMusic` reuses `Sabor.hears` (the song's own radius, the Músico himself, or riding his crossing), which reads synced state, so every peer works it out alone. A peer out of reach hears nothing, which is the point of standing close. Rejected: the song for the whole party (it would undercut the radius the numbers use).
- **D5 The shell owns its music.** The title loop plays under every menu and the endings' themes under the summary; a run's end used to stop all loops, which would have cut the theme the summary had just started. `stop_run_loops` keeps `SoundBank.shell_music()`. The run's own RunSounds calls it on exit.
- **D6 One theme per ending, shared where the mood is.** TODOS, LOS_QUE_LLEGAMOS and EL_NINO share the landing theme, SOLO and DEVUELTO have their own, and a run with no ending plays DEVUELTO's falling theme. The endings thread can point any ending to a new piece by data (`ending_music`).
- **D7 Levels by tier.** Two new `mix.json` tiers, songs at −21 dB and themes at −20 dB (±2), below the effects and near the existing stems, so speech and hits stay clear.

## Reference games

- **Shattered Pixel Dungeon** (`reference/shattered-pixel-dungeon`): `SPD-classes/.../noosa/audio/Music.java` (`play`, `playTracks`, `fadeOut`) and `Assets.Music` (a theme for the title, per-region tracks, tense and boss tracks), with `scenes/TitleScene.java` playing the theme. Borrowed: a title theme under the menus and a fade between pieces (D5, the bank's fades). Rejected: per-region shuffled tracks; ours follows events (a song, an ending).
- **Brogue CE** (`reference/BrogueCE`): no music at all; only a note glyph in `platform.h`. Nothing to borrow.
- **Dungeon Crawl Stone Soup** (`reference/crawl`): no music; its sound options are effects only. Nothing to borrow.
- **Don't Starve Together**: the wiki's "Music" page describes music by event (day, dusk, work, danger, boss, a season's theme) over silence most of the time, and instruments like the One-man Band that only those near hear. Borrowed: music tied to what is happening and heard only near the player (D4). Rejected: work music that plays whenever anyone chops (it would bury the beds).

## Risks

- **Nobody has listened.** The pieces are checked for level, clipping, length and seam by tests, not by ear. The hand playtest listens and retunes `mix.json` or the score.
- **Loop count.** Seven more loops can sound at once only in theory: songs play one at a time and the shell's music never plays in a run.
