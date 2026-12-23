## 1. In the dark

- [x] 1.1 `GameShell.covers_loads` in the running game; test a new run behind the line, solo.
- [x] 1.2 `IslandTravel.is_dimming`; test the island built on a covered screen, a host who did not ride, a stuck fade, leaving meanwhile, the window closed meanwhile, all solo.

## 2. Checks

- [x] 2.1 What stands on the screen in each long frame, in a real window, before and after; the closest test scripts, smoke, `openspec validate a-oscuras-se-carga --strict`; the full suite in the pull request's CI.
- [x] A friend's screen stays dark until the island arrives, whatever they press (`ScreenFade.still_to_come`), with tests over a connection (`test_a_oscuras_net.gd`)
