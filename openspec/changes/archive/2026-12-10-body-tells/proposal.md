# Proposal: body-tells

## Why

Four things a player needs to know are on screen only as numbers or small bars, and get missed (the project's DST study, rows "Meter idles", "Death moment", "Heat haze steps" and "Leak drip"):

- A teammate's worst need is in a small block at the side of the HUD; nobody looks there while walking with them.
- A player going down or dying is a pose swap between two frames. It has no weight, and in co-op "go get them" does not read at once.
- Calor is the meter players miss: its row hides while it rests and nothing on screen says it climbs until the sunstroke blur.
- At sea an open leak is a small jet on the deck and one line of text when it opens. How many are open is not said anywhere.

## What Changes

All four are drawing or mix only. Nothing changes the simulation, nothing is sent, and every peer draws them from the states it already has.

- **Meter idles.** A player who stands still shows their worst need on their body: a hand at the throat (Sed), hands on the belly (Hambre), hands on the knees with a slow heave (Energía), a hand fanning by the head with a drop of sweat (Calor), a sunk figure under a sagging line (Ánimo). Simple marks over the figure, rough first. The worst need wins and holds 2 s so two close needs do not swap every frame. Walking, crouching, swimming, downed and dead bodies show none.
- **Death moment.** A player on their feet who goes down or dies falls over (0.35 s), then lies still for 1.5 s while the Efectos and Ambiente buses drop 12 dB and come back over 1.2 s. For a teammate who went down, a "go get them" cue runs for 6 s: their off-screen pointer (`teammate-pointers`) is drawn twice its size through a new `TeammatePointers.emphasise`, and while they are in view a red chevron bobs over them. In co-op the local player's view rests on their own body for 1.5 s after they die, before they watch a teammate. No word, no count, no joke.
- **Heat haze steps.** A warm wash comes in from the screen's edges at 50, 75 and 90 % of the sunstroke level, each step deeper and stronger, its inner edge shimmering slowly. The alpha eases, so a step is never a flash; with "Reducir destellos" on it holds still. It goes during sunstroke (the blur says it then) and under a full screen. It is its own layer under the HUD windows and reads no screen texture, so it does not fight the Ánimo veil.
- **Leak drip.** Each open leak has a water drop drawn over it on the deck, dripping in three steps, and the same drop is drawn once per open leak of the viewer's vessel in a row right of the raft chip (6 at most).

## Solo

Every tell works with exactly 1 player, offline: the lone player's own body shows their need, their own death falls, holds and ducks the mix, the haze is their own Calor, and the leak marks are their own raft's. The two rules that need a teammate state their solo alternative: the "go get them" cue has nobody to send, so alone nothing is drawn (a solo player at 0 health is on the last stand, on their feet, which the existing HUD shows); the view's hold before watching does not apply, because a solo death goes to the run summary through the existing fade. Tests: `test_body_tells.gd` (solo and two bodies in one session) and `test_body_tells_net.gd` (host and client).

## Numbers (provisional, all in `game/resources/body_tell_tuning.tres`)

| What | Value |
| --- | --- |
| Need lines | Sed, Hambre and Ánimo under 35; Energía under 25; Calor over 60 % of the sunstroke level |
| Need hold | 2 s |
| Fall, still hold | 0.35 s, 1.5 s |
| Mix duck | −12 dB, 0.15 s in, 1.2 s out |
| Go-get-them cue | 6 s, pointer ×2, chevron 2 bobs a second |
| View hold (co-op, own death) | 1.5 s |
| Haze steps | 50, 75, 90 % of sunstroke; alpha 0.14, 0.24, 0.36; reach 36, 56, 80 px; 0.25 alpha a second |
| Leak drops by the chip | 6 at most |

## Calls made without the owner (review after playing)

1. The needs are marks drawn over the standing frame (and a 2 px sink), not new frames. New frames per look are an art task.
2. No sound is added for the moment; the mix only ducks. A solemn cue can be added to the sound bank later.
3. The "go get them" cue has no word, so nothing new needs translating and nothing can read as a joke.
4. The haze is a wash with a moving edge, not a distortion of the picture, so it needs no screen copy and cannot fight the Ánimo veil or the sunstroke blur.
5. A teammate's fall on another island or at sea also ducks the mix: a party is at most four.
