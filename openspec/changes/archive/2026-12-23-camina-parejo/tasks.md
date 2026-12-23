## 1. The pace of the steps

- [x] 1.1 A clock of each friend's own, told by the number of their last step; on the host the figure is drawn off its body by it, on a client the body itself; tests with an uneven line, a friend who comes back, one who is dragged, and exactly one player offline.
- [x] 1.2 The figure, a bird on its head, its name, bubble, marks, floats and swing go together; tests.

- [x] 1.3 After a cut of any length, or steps lost for good, the figure is soon with the body again and never leaps, on the host and on other clients; it does not turn round, also when they stop on an uneven line or their game hitched; tests of 0.5 to 5 s, and of every gap from one frame to 0.8 s.
- [x] 1.4 The light in the hand and the camera of a dead host who watches go with the figure; tests.
- [x] 1.5 A soldier who stops on a client's screen looks where he sees, and a load goes with the figure that drags it; tests.
- [x] 1.6 An animal that stops on a client's screen does not walk back, words that hang under a friend hang from the figure, and a thrown thing leaves the hand that is drawn; tests.

## 2. Checks

- [x] 2.1 Three copies before and after (`tools/net/bad_line.py --party 3 --acts walk`).
- [x] 2.2 Import, the related tests, smoke, `openspec validate camina-parejo`; the full suite in CI.
