# Tasks: float-breather

- [x] 1 `test_el_respiro.gd`: a 1-player case on the real body in deep water (seen failing first: 0.05 energy for 5)
- [x] 2 `SurvivalMeters._breathe` no longer stops for the swim state; `PlayerBody._meter_context`: a dive is not still
- [x] 3 Run bot: re-enters the island after a capture and presses through its scene; swim need, food kept over 70, breather before a crawl to eat and at a site with no energy, a way back from past the map's edge
- [x] 4 Run bot, seeds 1 to 20 (design.md)
- [x] 5 Full GUT (4,407 passing; `test_run_bot.gd` and `test_el_respiro.gd` run again after the last bot edits)
- [ ] 6 Not done: host and client by hand
