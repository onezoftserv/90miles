## 1. Code

- [x] 1.1 `RunSummary.CutBy`, who left and who is still on the way, headings, notes and the log's words
- [x] 1.2 The shell counts a guest who leaves alive, a host and a lone player who give up; `LibretaKeeper.counts_now` in one place
- [x] 1.3 A guest whose host leaves the run for later, who leaves during a call or comes back from one to nobody; the run with no file
- [x] 1.4 The profile kept with the summary and saved again on the way out; the run's file goes after it
- [x] 1.5 The confirm's lines for each role once the run counts, in Spanish and English
- [x] 1.6 What a second reading found: two windows on one computer, a full bank and a full disk between evenings, giving up while the run is put away, the question of a guest caught or down and of the last one alive; the endurance tools and the daily's plan (`que-viaje-es`, `lo-que-toca-hoy`, `lo-que-toca-al-grupo`) brought into line
- [x] 1.7 `CoopSession.hang_up`: a host who goes home or closes the window leaves no guest unpaid (found by `endurance_coop`, two real processes)

## 2. Checks

- [x] 2.1 `test_irse_tambien_cuenta.gd` with exactly 1 offline player: counted once, "Otra vez" and home, the first island, for later, the window, a full disk, companions, the question's size
- [x] 2.2 `test_irse_tambien_cuenta_net.gd`: a guest who leaves, twice, captive, during a call; a host who gives up while a guest is in the menu; the host's "Guardar y salir" and the evening after
- [x] 2.3 `endurance.tscn` (six runs and two in real frames) and `endurance_coop.tscn` (two processes, the three ways out)
- [x] 2.4 The suites of the run menu, the shell, the saves and the runs cut short; the smoke run; the pictures looked at in both languages
