## 1. The sounds

- [x] 1.1 `bat_crack`, `bat_foul`, `bat_homer`, `ball_out`, `ball_down`, `strike_call` and `out_of_gas` in `tools/audio/sounds.json`, rendered and looked at as pictures; bank, mix, licences, credits and captions.

## 2. Hearing them

- [x] 2.1 `AlBate`: four local signals where it draws, and the hand-written sounds gone.
- [x] 2.2 `BallSounds`, stepped by `CompanySounds`: the pitch, the catch, the strikes, the hits, the out and the ball on the sand; `PitchWatch`, for as many pitches as are on their way.
- [x] 2.3 `ToldGains`: `RunSounds` and `MetersHud` say nothing of what is told already.
- [x] 2.4 `GuardSounds`: the launch with no gas, for one friend and for the whole party, and the bag of food.
- [x] 2.5 `TradePanel`: one deal, one sound.
- [x] 2.6 `HudHoldPanel.choose_lit`: a finger's choice is heard as a key's.
- [x] 2.7 The other changes merged on 2026-12-22 and 2026-12-23 gone through for what is seen and not heard (design.md, D12, D14 and D15).

## 3. Checks

- [x] 3.1 `test_a_la_pelota_solo.gd`: each sound with one offline player, and in one session with others where friends matter; `test_toca_la_fila.gd` for the finger.
- [x] 3.2 `test_a_la_pelota_net.gd`: the game of ball, the launch and a guest's deal between a host and a guest.
- [x] 3.3 Import twice, the Python tool suites, the related GUT scripts, smoke.
