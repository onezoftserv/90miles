## 1. The sound

- [x] 1.1 Two more takes of `loudhailer`, written out in its recipe (`said`), rendered; bank, mix, licences and credits. Everything else is in the bank already.

## 2. Hearing it

- [x] 2.1 `JourneyRow`: the name of the act waits for the picture. `CornerSounds`: `act_change` with it.
- [x] 2.2 `AlarmSounds`: a level that a landing gave waits for the picture and for the name of the act, and is dropped with the run. `RunSounds`: no `arrival` for the landing that ends it.
- [x] 2.3 `PatrolForecast`: how long until a boat comes over the horizon, and until its lap comes near. `EarClock`: how much of the world goes by meanwhile.
- [x] 2.4 `Vitrola`: no tune begun just to be cut, and one cut in its first bars not counted.
- [x] 2.5 `SoundData.keeps_place_s` and `AudioManager.step_loops`: the march and the conga go on where they were.
- [x] 2.6 `DangerMusic`: a march is one while a boat is back within seconds, and the conga eases with nothing near.
- [x] 2.7 `GuardWord`: the all-clear waits, and is not said while a boat hunts.

## 3. Checks

- [x] 3.1 `test_que_la_musica_respire_solo.gd`: each with one offline player on the real first island and with its real boat, and with friends in one session where they matter.
- [x] 3.2 `test_que_la_musica_respire_net.gd`: a host and a guest over localhost, and who hears what.
- [x] 3.3 The bot's whole runs before and after, with the numbers in design.md.
