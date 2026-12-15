# Design: el-recado

## Context

- `CreatureSpawner` writes `WorldSky.norte = NorteTuning.level_for(world.stay_s, stage, norte_party)` every host frame. Level 1 at 120 s of stay (solo), the grey sky (`cloud_from_level` 2) at 240 s, and the party stretch 0.5 a player.
- A solar still drips one cup every `CraftingTuning.still_sun_s` (150 s) of sun, and counts none under the grey sky.
- The run bot sets a still on each island when it carries a nailon and a jug (`_set_still`) and waits for the next cup while the still is sunny (`_cup_worth_waiting`). The grey sky ended the wait, but did not stop the bot from setting the still.

## Decisions

### D1. Read only after the first line
The bot reads the norte once level 1 has come, because that is when the player hears "vienen nubes" and the weather window shows "Mar picado". Before it, the bot plays as a player who does not know the clock yet. A player who knows the clock from earlier runs could plan from landing; that is a veteran's edge and is left out of the bot.

### D2. Skip the still, don't just stop waiting
Stopping the wait at the grey sky already happened. The cost was in setting the still at all: a nailon torn, the hold, walking to it and back to take it down, and the launch window missed while doing so. A still is not set when `seconds_to_clouds <= still_sun_s`, and it is not tried again on that island. Rejected: a margin for the shade a still sometimes has. The bot sets stills on sunny ground, and the seed table showed no case where the margin mattered.

### D3. On by default for the careful bot
The careful policy stands for a person who reads the game's lines. el-norte's bot is kept behind `--norte-read=0` so that its rows can be compared. Other policies never read it.

### D4. Seconds, not levels, in the tuning
`seconds_to` sits beside `level_for` in `NorteTuning`, so the bot does not repeat the threshold and stretch arithmetic. A test checks that the two agree at the threshold.

## Reference games

- **Shattered Pixel Dungeon:** hunger is shown ahead (`Hunger` buff states "Hungry" before "Starving", actors/buffs/Hunger.java), and players plan from the warning. Borrowed: a warning is something to act on early.
- **Brogue CE:** the clock that matters is shown before it bites (the hunger bar's "Hungry/Weak/Faint" steps, `updateMinersLightRadius` and status text in Time.c). Borrowed: the bot acts on the first step, not the last.
- **DCSS:** autoexplore and travel stop on threats (travel.cc `_stop_travel` reasons) rather than reading timers ahead. Rejected for the bot: it would act too late.
- **DST:** wiki page *Seasons*: experienced players prepare before a season changes, not when it does. Borrowed: plan from the warning. No numbers or text from DST.

## Risks / Trade-offs

- A bot that skips the still loses cups on islands where the sky would have cleared, for example a new island. Each island's still is decided on that island, so nothing carries over.
- Rows without `--sight=11` (the all-seeing careful bot) read about 10 wins higher (30 and 32/40 here); they are not la-medida's careful player and are not used for the band.
