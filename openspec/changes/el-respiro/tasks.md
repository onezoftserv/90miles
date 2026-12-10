# Tasks: el-respiro

## 1. Measure
- [x] 1.1 Run bot, seeds 1 to 20, careful 1, careful 4, rusher 1, on main after wave 3
- [x] 1.2 Careful solo seeds 1 to 10 on f4256ea, ae01c85 and 5ccf7e8
- [x] 1.3 Traces of solo seeds 2, 4, 9 and 13

## 2. The rule
- [x] 2.1 `SurvivalTuning`: `breather_delay_s`, `breather_energy_per_s`, `breather_energy_cap`; `survival_tuning.tres` 5 / 0.5 / 25
- [x] 2.2 `MeterContext.still`; `PlayerBody._meter_context` sets it from the intent
- [x] 2.3 `SurvivalMeters._breathe`, `breathing()`; `spend_energy` starts the wait again
- [x] 2.4 `hud_text.tres` `no_strength` in both languages

## 3. The bot
- [x] 3.1 `_winded`: a breather before any errand, and an errand dropped for one
- [x] 3.2 A target out of reach only for want of energy is not marked bad
- [x] 3.3 Wades out of water it already stands in
- [x] 3.4 `dry_until_s`: no thrash at a build site over a drink that cannot be had

## 4. Tests
- [x] 4.1 `test_el_respiro.gd`: 10 meter cases, 2 on the real body of 1 offline player
- [x] 4.2 `test_interact_prompt.gd`: the new line
- [x] 4.3 Full GUT
- [x] 4.4 Run bot after, seeds 1 to 20 (design.md table)

## 5. Not done
- [ ] 5.1 Host and client by hand
- [ ] 5.2 The three causes in design.md "What is left"
