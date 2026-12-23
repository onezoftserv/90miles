## 1. The frame

- [x] 1.1 `PhoneFrame`, `PhoneFit`: the shell in its view, the scale, the bars, the camera hole.
- [x] 1.2 `run/main_scene.mobile`, both landscape ways, and the shell leaving the outer window alone (`framed`).
- [x] 1.3 Messages named from the inner view, checked between two programs (`phone_coop.tscn`).

## 2. Fingers

- [x] 2.1 `TouchControls`: the stick, the buttons, what is on the glass when, the chat wheel.
- [x] 2.2 The buttons' pictures and the letters that name them (`tools/art/touch.py`), with their licence.
- [x] 2.3 Every other finger as a pointer; near misses; two taps for an oficio and a recipe.
- [x] 2.4 The phone's keyboard on a tap; Ajustes and Controles without what a phone has not.

## 3. The phone's habits

- [x] 3.1 Back, leaving, coming back, the run kept.
- [x] 3.2 Large letters and one press on the first launch.

## 4. The program

- [x] 4.1 `build.py --for android`, the preset, the speed readout of a copy to try.
- [x] 4.2 `android.yml` and `check_android.py`: played on an emulated phone.

## 5. Checks

- [x] 5.1 Tests, with exactly 1 player and with a computer's: `test_con_los_dedos.gd`, `phone_tour.tscn`, `phone_coop.tscn`, the tools' tests.
- [ ] 5.2 Played on a real phone by the owner (`TASKS.md`, "v1.5").
