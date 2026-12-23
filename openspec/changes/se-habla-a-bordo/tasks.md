## 1. Rules

- [x] 1.1 `SeaTalkKeeper` (host): the moment of each crossing under way, who speaks (whoever spoke least), which line (once a run, the unheard first), the gaps and the limits; quiet under danger, with a rider in the water and after a death; saved with the run.
- [x] 1.2 Every peer: the riders of that crossing see the line by the companion drawn aboard and keep it in their profile.
- [x] 1.3 `CallWindows`: a speaker at sea is heard by the riders alone, and the window goes under the vessel, out to the speaker's side and clear of the prompt.

## 2. Lines

- [x] 2.1 200 lines, twenty for each of the ten companions, Spanish and English.
- [x] 2.2 Read by three reviewers (Cuban voice, English, facts).

## 3. Checks

- [x] 3.1 `test_se_habla_a_bordo.gd`: every companion has words for every moment, in two rows at most in both languages; where the window goes.
- [x] 3.2 `test_se_habla_a_bordo_solo.gd` (one player, offline): the moments in order; turns; nothing under danger; once a run, the unheard first; to one who fell in; in the water; after a loss; swimmers; the window under the raft.
- [x] 3.3 `test_se_habla_a_bordo_net.gd` (host and client): the same words on both riders' screens, and none for a player who does not ride.
- [x] 3.4 Seen in the running game, Spanish and English; the call-window, crossing, language and companion tests; the full suite in CI.
