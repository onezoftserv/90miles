# Proposal: travel-fade

## Why

Every threshold in a run is a hard cut today: the raft launches and the island is gone in one frame, a crossing ends and the next island is simply there, and the run's end swaps the game for the summary. The DST study (`docs/REFERENCE_DST.md`, "Fade around travel" in the engagement review, wave 1) calls this the cheapest way to give each island a threshold: a fade, a line to read in the dark, and a colour that tells the ending before a word is read. The later "sleep through the night" idea needs the same fade layer.

## What Changes

- **A screen fade in the shell.** A new client-side layer, `ScreenFade` (`game/scenes/shell/screen_fade.tscn`), over the HUD and the screens and under the run menu.
- **Travel fades to black.** This peer's own launch, the end of its own crossing and every island load (the next island, a restart after a capture, a release) fade out in 0.4 s, hold, and fade in in 0.4 s. A crossing's end and the island that loads after it are one fade.
- **The libreta line is the loading line.** The line the libreta writes for the island reached reads on the covered screen, with its "Día · Milla" header; the hold is then 1.5 s, otherwise 0.15 s. The card on the HUD still shows the same line afterwards, so a player who skipped the fade can read it.
- **The ending's colour.** The run's end fades to white when this peer landed (the journey's last mile) and to black for every other ending (death, the cutter). The summary, or the landing card, is already up under the fade.
- **Skippable.** Any key, button or mouse press after the first 0.25 s clears the fade in 0.2 s. The press still reaches the game.
- **Reducir destellos.** The settings have no reduced-motion option; the existing "Reducir destellos" is the closest. With it on, the landing fades to a soft sand tone, never to full-screen white. Black fades are unchanged.
- **Never left black.** 5 s after the screen stopped being clear the fade clears itself, whatever asked for it.
- **No blend behind a fade.** While the screen is covered the day's tint snaps to the current phase's own colour and keeps it for the rest of that phase, so a phase that changed (or was still blending) in the dark is never seen blending as the fade clears.
- **An API for later features.** `fade_out(colour, seconds)`, `fade_in(seconds)` and `is_busy()`, for sleeping through the night.

## What does not change

The fade is drawing only. The host loads the island, starts the crossing and ends the run in the same frame as before and waits for no peer's fade; nothing is sent; each peer fades by itself. The player is live on the new island while the fade clears (at most 2.3 s, or one press).

## Solo

Everything here is one peer's picture; it needs no teammate. One offline player gets every fade. Tests run with exactly 1 player, offline (`test_travel_fade_solo.gd`).

## Numbers (all in `game/resources/fade_tuning.tres`)

| What | Value |
| --- | --- |
| Out, in | 0.4 s, 0.4 s |
| Hold with a libreta line | 1.5 s |
| Hold with none | 0.15 s |
| Skip: not before, clears in | 0.25 s, 0.2 s |
| Safety time | 5 s |
| Travel, death and cutter | black |
| Landing | white (soft sand with Reducir destellos) |

## Calls made without the owner (review after playing)

1. The loading line is the line the libreta writes on arriving (it looks back on the leg just made). It is not a separate pool of tips; the study's "tips that turn into lore as runs pile up" is left for later.
2. The game is live under the fade. A fade that held the player's input or the island's creatures would change the simulation, which the brief forbids.
3. "Reducir destellos" stands in for reduced motion: it only softens the white. A real reduced-motion setting, if the owner wants one, would also shorten the fades.
4. A launch fades too (0.4 + 0.15 + 0.4 s), with no line.
5. The capture scene keeps its own panel; only what follows it (the restart island, or the run's end) fades.
