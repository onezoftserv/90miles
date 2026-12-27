## Why

Read again against the game on 2026-12-27, what went in on the 23rd. `habla-por-uno` says that no line of the player's own names a party that is not there, and its test read half of the files such lines live in. Eight lines were left. Among them "And we have to get there" when somebody alone is worn out, "We're out of sun" on the reef, "de donde varamos" in the libreta after the bottle, "más paciencia que to' nosotros juntos" of Marisol to a lone player, and the farewell a survivor gives a friend by themselves, "Le hicimos su despedida".

`un-tiburon-y-sangrando` took "easy, I'm not bleeding... yet" away from whoever bleeds. The shark also goes for whoever has no strength left, and to them it still said to be easy.

Two rules contradicted others: the tide's chamber does open by the coast cay's guard post and the lighthouse keeper's house, and a countdown does hold the weather window over the weather's name, the wind's and the norte's. And with the sounds in writing, a crab nest read "Cueva inquieta" on islands that have no cave.

## What Changes

- Those lines speak for one, in both languages, and the test reads every file that holds the player's own words.
- Whoever sees their first shark with no strength left says so.
- The nest's written sound is "¡Cangrejera!", the name it has everywhere else.
- The rules on the chamber and the weather window say what the game does. No rule of play changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "The player speaks for one".
- `libreta`: "A sight line for whoever bleeds", and for whoever is worn out.
- `island-generation`: "The low-tide chamber", "A roof is no cave".
- `weather-daynight`: "Weather label", "Squall forecast", "Telling the norte".

## Impact

- Text: `voz_propia.tres`, `meter_voices.tres`, `duelo_lines.tres`, `libreta_lines.tres`, `marisol_libreta.tres`, `bottle_tuning.tres`, `sound_bank.tres` (one caption), `creatures/reef_shark.tres`.
- Code: two fields in `CreatureData`, `AlbumKeeper`, and the comments of `TideBand`, `TideKeeper`, `SquallForecast`, `Objective` and `RecuerdosScreen`.
- `test_habla_por_uno_solo.gd` and `test_un_tiburon_y_sangrando_solo.gd`, with exactly 1 player, offline.
