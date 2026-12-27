One pull request, right after `el-amarillo`.

## 1. The vote

- [ ] 1.1 `Asamblea` (`scripts/npc/asamblea.gd`), pure: who can vote, hands and calls by body, two headings, a clock it is given, `decided()` (the hands still down cannot change it), `count()` with the tie rule, who lost on this island and who on the last one before. No scene, no session.
- [ ] 1.2 `IslandTravel.head_for(choice, by_peer) -> bool`, host only, over `_heading_set`; `turn_heading` calls it. `RumboKeeper._on_post_used` asks El amarillo's keeper first: with him there, nobody gone, no needle among the ways and two who can vote, the hold is his.
- [ ] 1.3 In `AmarilloKeeper`: `raise_hand(heading_id)` (`any_peer`, `call_local`, reliable) with its checks; the whole state to everybody on each change and how it ended, last; to a joiner by `tell_joiner`, only an open one; the clock from `Time.get_ticks_msec()`; who can vote counted again every step (dead, dropped, gone, asleep). `heading_held` cuts it with its line; another island loaded, other choices on the arrow, no hand up or fewer than two voters end it as if never called.
- [ ] 1.4 Who lost, and who has called theirs, in `RunSnapshot` (`KEPT`, by body, and in what `meet_again` gives back to friends); the open vote in `LEFT`.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. What is seen and said

- [ ] 2.1 `VoteCard` (`scenes/ui/vote_card.gd`), opened by the role's `open(hud)`: a panel of the HUD's own variation (so marks and balloons keep off it), a title with the seconds, two rows with key, name, print and hands, six lines at most in large letters. Nothing takes focus. The keys go to whoever has a list open. `LibretaCard` and the sign's note wait for it. `test_la_ficha_en_grande.gd` learns it.
- [ ] 2.2 `RestKeeper._input`: the two keys do not break the dominoes table while a vote is open. `touch_controls.gd`: a touch on a row, as a touch on a prompt is read today.
- [ ] 2.3 From the vote's last state, on each peer: the minutes by `CoopSession.show_call` with the numbers as words, the row with the heading and its print, the line of who lost, the libreta. `RumboWords`' own handler of a turn stays as it is. The post's prompt.
- [ ] 2.4 The lines of `lines.md`; the two of the libreta; the two of a run of one.
- [ ] 2.5 The drawings (`docs/v2/art/a-mano-alzada.md`): the hands by place, the arrow's little board, the time's bar and the card's measures at both sizes of letters and on a phone; `ui_kit.json`, `test_ui.py` and the two `License.txt`.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. Tests and documents

- [ ] 3.1 `test_a_mano_alzada.gd`: `Asamblea` alone, every ending of a vote for 2, 3 and 4 voters; when it is decided, for every way of raising the hands; the turns of two friends over three islands, with a second vote on one of them; abstentions, a voter gone, the calls spent and not.
- [ ] 3.2 `test_a_mano_alzada_solo.gd`, exactly 1 player, offline, through the shell: the arrow turns at once beside him, no card, his two lines and no third; a second player who joins and leaves again.
- [ ] 3.3 `test_a_mano_alzada_net.gd`, a host and two clients, one of them a guest: a hand from afar, moved, a drop, the caller's drop, a joiner in the middle and one just after, a launch in the middle, a capture in the middle, a rejoin with the turn to win, a hand from somebody at sea, one at the dominoes table, one asleep who is not woken, the needle.
- [ ] 3.4 The tests of the arrow for two players (`test_los_rumbos_net.gd`, `test_la_travesia_net.gd`) stay as they are: he is held off there.
- [ ] 3.5 The bot with 2 and 4 (design D18): 20 runs with `--heading=random` that turn every arrow; no vote left open, no run stuck.
- [ ] 3.6 Captures looked at one by one: the card with the longest names and prints, both languages, both sizes of letters, on a phone, over each island at night.
- [ ] 3.7 Two real windows by hand: one calls it, the other raises a hand from the other end of the island with a crafting list open and closed.
- [ ] 3.8 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/REFERENCE_DST.md` (one line: votes about the road, not about people), `docs/v2/new-content.md` (built), `tasks/a-mano-alzada.md`.
- [ ] 3.9 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
