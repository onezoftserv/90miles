# Design

**D1. A real kill.** `Popen.kill` ends the program on Windows as the Task Manager does: no close request, so nothing is saved on the way out. A power cut also loses what the disk had not written yet; this does not try that.

**D2. Every frame a save.** The player script sets the run's saving interval to 0, so a kill at any moment has a fair chance of falling inside a save. The game's own interval stays 3 s.

**D3. Health as the witness.** The player is hurt a little all the time, and what the file says is printed. The next launch must show the same seed and no more health. The other things a run keeps are covered by `test_la_pausa_larga.gd`, which needs no Windows.

**D4. References.** No game mechanic is designed here, so the reference games were not consulted again; la-pausa-larga's design has them.

**Solo.** The check is a 1-player run, offline, with no port opened. Co-op runs are not kept yet.
