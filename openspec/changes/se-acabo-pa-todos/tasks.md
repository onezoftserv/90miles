## 1. Code

- [x] 1.1 `tell_put_away(kept)`, `called_off`, and the count of words not answered
- [x] 1.2 `GameShell._abandon` tells first; `_until_heard` for both ways out; the last one wins
- [x] 1.3 The guest's window, summary, log and title for a run called off; nobody on it is still on the way
- [x] 1.4 "Se desconectó" for a player removed after a disconnect
- [x] 1.5 The window closed, or the run given up after "Guardar y salir", while the word is on its way; the guest's log beside its host's on one computer
- [x] 1.6 The words in Spanish and English; the host-lost screen of a fallen line no longer guesses that it may have been given up

## 2. Checks

- [x] 2.1 `test_irse_tambien_cuenta_net.gd`: the friend's screen, the first island, a friend who does not answer, saved after all
- [x] 2.2 `test_irse_tambien_cuenta.gd` with exactly 1 offline player: the summary shows at once
- [x] 2.3 `test_run_summary.gd`: whoever went home did not die
- [x] 2.4 Two real processes, the three ways out
- [x] 2.5 The suites of the run menu, the saves and the runs cut short; the smoke run; the screens looked at in both languages
