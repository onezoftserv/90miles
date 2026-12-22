## 1. A run's end

- [x] 1.1 The profile is written before the kept run goes, and the file goes with the summary; test the order, and a power cut with and without the profile.
- [x] 1.2 A profile that can't be saved leaves the kept run; test it, and a disk that has room again when the summary is left, with a kept run, with none, and with one that still waited for its file.
- [x] 1.3 Nothing is written to the file after the end; test a run that ends with the player alive.
- [x] 1.4 A kept run whose end the log has is over, solo and the party's; test the same seed played again.

## 2. No kept run is lost unasked

- [x] 2.1 "Jugar solo" and "Hospedar partida" ask while a kept run is in doubt, and look again when pressed.
- [x] 2.2 A new run begun in doubt is kept once the file is nobody's, solo and hosted; test another window that plays on, one that leaves its run for later, and one whose run ends.
- [x] 2.3 A yes is for one save of one run; test "Otra vez" and a rematch with another window's run in the file, and a run played on after the yes.
- [x] 2.4 The offer is taken back when the run behind it is gone or played elsewhere.

## 3. The furthest mile

- [x] 3.1 Kept with the run and put back, solo and the party's; an older file still loads.
- [x] 3.2 Only a landing has the last mile.
- [x] 3.3 The host tells it to whoever joins; test a guest who comes back, and one who comes back to the summary of a run that ended at sea.

## 4. Checks

- [x] 4.1 Import twice, smoke, the nearby tests, `openspec validate aunque-se-vaya-la-luz`; the full suite in the pull request's CI.
