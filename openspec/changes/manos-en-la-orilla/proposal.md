# manos-en-la-orilla: something to do while the others finish

## Why
Timed second by second with four careful run-bots (2026-12-23, nine whole runs): somebody stands beside a friend who is still working 14 to 17% of the time ashore, up to three minutes in a row on the first islands and nearly seven on the fifth, and all four wait for the dark another 18 to 20%. Lying down makes the second kind fly, and the screen says so. Nothing says what to do with the first. At sea the game has told free hands of a job since `las-manos-libres`. Ashore it told them to wait.

## What Changes
- When the goal row leaves a player nothing to do for a while, the notice row names one thing that helps: drinks and food for the trip, a spare plank and rope, watching for the patrol boat, a drink for the thirstiest friend, a fire far off to draw the guard, the fishing line, or a ball game with a coconut and a stick.
- Friends begin with different ones. Each is said once an island, and never over another line, a danger or a paper.
- Alone, only what one person can do.

## Capabilities
### Modified Capabilities
- `ui-shell`: "Free hands ashore are told a job".

## Impact
A new watch on the HUD (`ShoreJobs`), its numbers (`shore_jobs_tuning.tres`) and eight lines in both languages. It reads what every peer has and changes nothing in the run: no number, no item, no rule. `HandOver.raises` is now public.
