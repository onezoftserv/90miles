## Why

The owner slept a night, saw their energy not come back and could not tell why (2026-12-23; `el-sueno-cunde` fixed that rule). The same question was then put to every meter, on a first evening played by hand and in a list of everything that raises or lowers one. The numbers were all there and none of the reasons:

- Sed falls twice as fast in the sun and three times in the sea, and the arrows never say which.
- A hurt body mends by itself, but only with Hambre and Sed at 50 or more. Nothing in the game said either half.
- "Hay que parar un rato", says the balsero with no strength. Stopping gives breath back up to 25 and then nothing, and nothing said that it had stopped.
- Out of strength one crawls, and nothing said why or how to get out of it.
- On the first dark night Ánimo falls 5 a minute with no word about it.

## What Changes

- **A word beside each bar**, only while it moves out of the ordinary or does not come back: "al sol", "nadando", "sana", "cogiendo aire", "soledad"; and where the player can do something, what: "toma", "come", "come o duerme".
- **The balsero says each rule once**, the first time it happens to them: that the body mends by itself, which of food and water it lacks, that breath stops at a quarter, that the dark is worse alone; and that they are out of strength, every time.
- **The arrows stop flickering** on drains that sit exactly on a threshold.

No number changes. The rules themselves (mending all or nothing at 50, the sea's thirst while floating) are written down for whoever balances the game.

## Impact

- Specs: `ui-shell`.
- Code: new `meter_why.gd`, `why_tags.gd`, `meter_lessons.gd`; `meters_hud.gd`, `meter_trend.gd`, `meter_bar.gd`, `meter_voices.gd` with its lines, `run_hud.gd`, `player.gd` (`meter_context()`), `survival_meters.gd` (`mend_lacks()`, `wounded()`), a word for each aura in `animo_auras.tres`.
