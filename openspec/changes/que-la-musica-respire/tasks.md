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

## 4. After two readers

- [x] 4.1 `AlarmSounds`: a page of the libreta under a landing's dark is not heard over `arrival`, and one that the dark did not show waits for the picture.
- [x] 4.2 `RunSounds`: a dead player who watches the last landing hears the vessel come ashore.
- [x] 4.3 One number for every boat: `Vitrola` asks `DangerMusic.march_due` whether the march would stop a tune before it was heard, and `quiet_before_s` is gone.
- [x] 4.4 `PatrolForecast.is_kept_in`: a boat in port after a squall holds a tune back, and no march.
- [x] 4.5 The older requirements that this change bends are in its spec: the tune of a place, whose turn it is, and the danger stem.
- [x] 4.6 Their tests, with one offline player each, and one over localhost for the friend who died. The bot's runs and the tables of design.md once more.
