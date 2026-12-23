## Context

Read in the code at `5f42786b` (`v2-specs/facts/d5-score-and-release.md`, Part 1, and `d3-kept-runs.md`).

- `GameShell._furthest_mile()` is asked once, when the run is over: 90 after a landing, else the largest of `sea_mile` (a variable of the shell, set when a crossing ends and lost with the program), the furthest island's mile, and each crossing still under way.
- The clock: `WeatherManager.sky.clock`, `day` from 1 and `time_of_day_s` from 0 (06:00) to 720. One real second is two world minutes. Sleeping runs the whole engine faster, so world time counts it by itself; a pause alone stops it.
- `_check_run_over()` runs on each peer when its own copy says the run is over. A guest works out how far a crossing has got by itself, and one who joined late starts with `sea_mile` 0.
- Two counts lie for this use: a summary's row says `dead` of somebody who only lost their connection (cause `REMOVED`), and `companions_saved` also counts those who stayed with the family.
- `RunSave.about` (`que-viaje-es`) is the place in the kept file that `arrival` and `now` do not overwrite.

## Goals / Non-Goals

**Goals:** one order that cannot be argued with; one place that knows mile and minute; the same result on every player's screen.

**Non-Goals:** where results are shown or sent (`lo-que-toca-hoy`, `lo-que-toca-al-grupo`, `la-cola-de-hoy`); proof that a result is honest; points, which stay as they are.

## Decisions

- **D1. `RunMark`, one owner.** A node of the travel, on every peer. Each physics frame it works out the furthest mile with today's rule; when it is more than it had, it keeps the mile and the world minute. Every frame and not at each save: saves come every 3 seconds, which is 6 world minutes, and the count goes by 5. `GameShell._furthest_mile` asks it. A guest's starts from the host's mile, which goes in the world's state each guest gets on starting, joining or coming back (`mile`, one more key in `WORLD_STATE_TYPES`; the minute is only the host's business), so the summary and the count do not differ there either. A landing writes its hour too: when `travel.landed` turns true the minute is written once more, though the mile was already 90 (it rounds to 90 when 97.5% of the last crossing is behind), so a landing has the hour of stepping ashore.
- **D2. World minutes since 06:00 of day 1:** `((day - 1) * 720 + time_of_day_s) * 2`, whole. The day of a mark is `minutes / 1440 + 1`.
- **D3. The number** (agreed with `docs/v2/steam.md`; never above 91,999,999, so it fits 32 bits):

```
reach * 1_000_000 + people * 10_000 + earliness
reach      the furthest mile, 0 to 90; 91 for a landing, read from `travel.landed`
           and never from the mile, which rounds to 90 a little before the shore
people     10 + companions ashore - players dead at the end, kept in 0..99;
           10 for whoever did not land
earliness  9_999 - (minutes of the last mile / 5), never below 0
```

  Miles alone are not enough: the careful bot landed 12 of 20 trips, all tied at 90. Time before people would reward leaving Marisol on the pier.
- **D4. Twelve whole numbers beside it**, in this order, for ever; a new one goes at the end and raises the first: layout (1), series, size of the party, landed (0 or 1), ending, minutes of the last mile, days of the trip, companions ashore, players dead, oficio, challenge (0: none; with medidas, the sum of their fixed numbers, `las-medidas` D7), sittings. The mile is not among them because it is in the number (`RunScore.mile()`). Sittings are 1 and the series is `Serie.NUMBER` for every run, until `lo-que-toca-hoy` keeps both with the trip.
  - *Ending*: 0 everybody dead; 1 to 6, `DataEnums.Ending` plus one; 50, given up.
  - *Oficio*: 0 none, 1 Pescador, 2 Mecánico, 3 Maestro, 4 Médico, 5 Músico, 6 Ex-militar, 7 El Recomendado. A list in the code, and a test that says when an oficio has no number. Never the folder's order.
  - *Players dead*: rows with `dead` whose cause is not `REMOVED`. A friend whose line dropped while standing is not a loss, or groups would leave out whoever has the bad line. One who died and came back is alive.
  - *Companions ashore*: only when landed.
- **D5. Who started, and how many.** `RunMark` keeps, on the host, the largest number of players connected at once, dead ones too, and the player ids of those who were there when the trip started. A guest with no id counts by their connection, and is somebody new if they drop.
- **D6. One message.** When the host's run is over it makes the count and sends the number and the twelve to each guest, reliably, with whether that guest started the trip; the oficio in it is that guest's. The message also carries the run's name and date, because somebody let into the lobby gets no world state. While the host still has the run that ended, it sends the count again to whoever joins or comes back, with a body or in the lobby: the friend whose line fell in the last crossing is the one who would miss it. It may arrive before or after the guest's own summary, so it stays in the session (`CoopSession.score`, with a signal) and whoever needs it looks twice. If it never comes, because the host is gone, there is no count, and nobody makes one up.
- **D7. Checked on arrival:** from the host only, twelve numbers, each in its range, once a run. It is still only the word of the host's game.
- **D8. Kept in `about`:** `mile`, `minute`, `most`, `began`. Going on starts from them; they are the furthest ever and not the "worst of the two" that `worst()` works out for the rest. A file without them starts from its island's mile, at the hour it has.

## References

- **DCSS** (`hiscores.cc`, `scorefile_entry::init`, `init_death_cause`; `hiscores_new_entry` keeps the list in order of `points`): one number orders and a line of fields says how it was; turns count only among winners. Borrowed: both halves, and time after how far. Rejected: points for experience, runes and gems, which here nobody could explain to a friend.
- **Shattered Pixel Dungeon** (`Rankings.calculateScore`, `Rankings.scoreComparator`): depth, gold, exploration and wins make one number with a multiplier for challenges, and a tie is broken by a random id. Borrowed: the depth first. Rejected: the multiplier, and a tie settled by chance.
- **Brogue CE** (`RogueMain.c`, `gameOver`; `rogueHighScoresEntry`): gold carried out decides. Rejected; borrowed the short line that tells how it ended.
- **Don't Starve Together** (wiki "Death/DST"): days survived and what killed you, with no order between players. Borrowed: those two are what people tell each other.

## Risks / Trade-offs

- **Everybody who dies on the first island is tied** at mile 0, minute 0. True to life: they are all still in Cuba.
- **A strange landing:** 91 beats any mile, even one with four dead ashore. They landed.
- **A mile more, a day late** beats a mile less, early. It is the rule people expect.
- **Two window sizes of the same crossing** do not matter: the mile comes from the crossing's progress on the host.
