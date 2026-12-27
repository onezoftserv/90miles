## 1. The mend

- [x] 1.1 The 33 sets of the list, `HudText`, `AnimoTuning` and `Hunt` keep what they read
- [x] 1.2 The map paints a friend's mark on a copy of its picture: with no screen a texture gives out the image it draws from, and the mark kept the first friend's colour
- [x] 1.3 `coop_full_run`: a guest stops when its host's program is over
- [x] 1.4 The gamepad player (`pad_bot`): in a window it does not go round and round over the same buttons, and on the raft it reads the prompt standing still

## 2. Tests

- [x] 2.1 No script reads its shared set each time it is asked (finds 36 on the main before this); every shared set is the same object the second time; one player beside a finished raft, offline, as before
- [x] 2.2 The files that ask for the sets, and the smoke run

## 3. Played

- [x] 3.1 The same seeds alone, before and after: the same runs to the second
- [x] 3.2 Whole runs alone and with others, every shared set compared at the end with its file: none written into
- [x] 3.3 A co-op run whose host fails on its deadline: its guest is gone within a second
