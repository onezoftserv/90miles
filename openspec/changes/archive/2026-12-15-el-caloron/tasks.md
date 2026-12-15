## 1. Data
- [x] 1.1 `resources/weather/caloron.tres` (reef family 0.4, day only, heat ×2, thirst ×2, glare, start line)
- [x] 1.2 `WeatherData.start_line`

## 2. Reader
- [x] 2.1 `ClimateState.thirst_factor` written by `WorldSky`; `MeterContext.thirst_factor` from the player
- [x] 2.2 `SurvivalRules.thirst_drain` multiplies by it out of the water by day
- [x] 2.3 `WeatherWatch` on the run HUD says a weather's start line once

## 3. Tests
- [x] 3.1 `test_el_caloron_solo.gd` (1 player, offline): data and odds, the rule, the sky writing it, the line said once
- [x] 3.2 Re-pins: `test_el_alisio.gd` (the trade wind's reef share), `test_las_prendas.gd` (the heat dome glares)
