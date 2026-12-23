## Why

The owner asked for a full pass over the art, "looking at each thing by itself", the HUD by name (2026-12-22). Looked at one by one, the HUD's pieces had these faults:

- The six meters are told apart by a word and a bar 38 px wide; nothing is found at a glance.
- The twelve slots are light grey whether they hold something or not, so the strip is the brightest thing on the screen and an empty bag looks like a full one.
- The day, the way and the goal are three bands left of the middle, because the clock's row was fitted beside the weather. The sun and moon marks are 5 px blobs.
- The item's line and the weight are dark bands as wide as they could ever need, mostly empty.
- A teammate's bar is 22 px wide; the raft's is 2 px tall.

## What Changes

- Each meter gets a 7×7 picture before its word, and a bar 10 px longer.
- A slot that holds something is lit sea blue; a free one is a dark hollow. The selected ring stays on both.
- The clock's line and the journey's share one window in the middle of the screen, the day's strip over the way's. It closes up while a note covers the second line. The sun and the moon are drawn at 7×7, the goal has a small flag.
- The item's line, the weight, its hint and the weather are windows as wide as their words.
- Teammates: a 34 px bar, the colour chip beside the name. The raft's chip: a small raft before its words and a 5 px bar.

## Impact

- Specs: `ui-shell`, `inventory-hud`, `survival-meters`, `secret-cay`.
- Code: `tools/art/ui_kit.json` and the pieces it builds, the theme, the HUD's scenes and scripts. Drawing only: no rule, number, text or message changes.
