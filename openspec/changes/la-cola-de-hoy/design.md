## Context

Read in the code at `5f42786b` (`v2-specs/facts/d4-screens.md` and `d5-score-and-release.md` in the project files) and agreed with `docs/v2/steam.md`, "Score tables".

- The page of the day has one column (`lo-que-toca-hoy`, `lo-que-toca-al-grupo`). The profile keeps the last 100 trips of each list with number and details (`DailyLedger`), and a row knows how to say itself (`RunScore.row_text`).
- `NetBackendTable` already picks a backend by the copy's feature tags, with ENet when there is no other. A store's copy is another export.
- `docs/v2/steam.md` keeps the store in a small class that is no autoload and is safe with nothing behind it; its table's row and its clock plug in here.
- The mock-up in `docs/v2/lo-que-toca-hoy.png` shows a month by weekdays. Its pale digits measure 2.6 to 1 against the paper, where our own rule asks 4.5, and a month by weekdays can need six rows, one more than fits.

## Goals / Non-Goals

**Goals:** a month one likes to look at; the whole path of a table tried without any store; nothing that waits, blocks or nags when there is none.

**Non-Goals:** Steam's row and Google's; a table of the world as the first thing one sees; proof that a result is honest; streaks, prizes for coming back, reminders.

## Decisions

- **D1. `ScoreTable`, a class whose own methods do nothing.** `ready()` false, `now()` -1 (seconds since 1970 in UTC by the store's clock, as `DailyDate.now` gives them; -1 when there is none), `account()` "" (a short sum that says whose table entries these are, never a name), and `open(name, make)`, `read_mine(name)`, `send(name, number, details)`, `read_friends(name)`, `read_around_me(name)`, `poll(delta)`, with one signal, `answered(name, what, ok, rows)`. `ok` says whether the store answered at all: "there is none" and "it could not say" are two answers, and a second try goes up when they are taken for one. `open` with `make` false only looks: a page that is opened and closed makes no table, because a store has room for so many and no more. An answer that comes late or a second time is dropped. A store's row is a subclass; none is the class itself. The shell holds one, picked by feature tag as the net backend is, and polls it. Each question is answered, once, within 5 seconds of being really asked (a store that takes one at a time keeps the others in line) or counts as not answered; no caller waits for one to go on.
- **D2. `ScoreRow`:** name, number, details, place, whether it is mine. Number 0 is "set out" and goes with no details, so it is not checked against any. The place is counted from the friends' own list; for those around me it stays 0 and is not shown, because a store counts there every liar and everybody who only set out. What comes from a table is somebody else's word: the name is cut at 24 letters and shown as plain text; a row whose twelve do not lead to its number (`RunScore.from_row(...).number()`), or that is out of range, is left out.
- **D3. The table's name** is `diario-<series>-<date>-solo` or `-grupo`, the date as 2027-03-13. A store makes it, highest first, the first time somebody sends something to it. Two a day.
- **D4. What is sent, and when.** At the start of a counted trip, 0; at its end, the number and the twelve. The table keeps the best, and any result is more than 0, the lowest being 100,000. The row remembers what went (`sent`: nothing, the 0, settled) and whose it is (`who`: the table's `account()` when the trip began, "" with none). Settled is that the result went, or that another was there already: either way it is not asked about again. A trip marked `apart`, one repeated, one with no count and one of another series send nothing at the end: their 0 stays and reads «en camino». Every result goes as one that waited (D5), the lone player's too: the table keeps the best, so nothing but asking first stops a better second try, made on another computer while this one had no connection, from taking the place of the first.
- **D5. What waits.** When a trip ends, and when the page or the title shows, and the table is ready, results of today or before with `sent` behind are sent, one at a time and only after `read_mine` of that table answered (`ok`) that there is no result. Today's go first and then the newest, at most 6 of other days in 10 minutes: a store refuses whoever sends too many, and today's must not be the one refused. With no answer nothing goes. If this copy sent the 0 and the table says there is nothing at all, the answer is false: nothing goes either. One that fails is left for the next start and the next one goes on. A result is sent only with the account in `who`; two people on one computer share its profile, and hers must not go up under his name. One begun with no account in goes with whoever is in.
- **D6. The try on another computer.** Only the lone player's: a party's start waits for no table, since the host knows of each player what their own copy tells it. The page asks for my entry when it shows. With a table ready, "Salir solo" uses that answer when it is less than a minute old and otherwise asks again, for 3 seconds at most, before the trip of another day is asked about or closed (`lo-que-toca-hoy`, D11). A result there: the day is ended, with that row. A 0 there and nothing here: it is under way somewhere else, and the page says so. No answer: the trip starts. Playing offline is as good as playing; the row will sort it out later or never.
- **D7. The clock.** `DailyDate.now` is the table's when it has one. The rest is `lo-que-toca-hoy`'s.
- **D8. The line shows friends.** Up to six rows: the first five and mine, wherever I am, with my place. Then who has set out. When no friend has gone and the store can say who is around me, those. Under it, always, the sentence about one's word. There is no world's first: with nobody checking, it would be the best liar's.
- **D9. With no table, the line is one's own:** the five furthest of the last hundred, with their dates. It is not an apology for a missing store, it is a line of one.
- **D10. One switch for both halves,** "Por mi cuenta" and "Con mi gente", since every date has two trips and they are two lists. It opens on the list with the newest date: «Con mi gente» when both have it, «Por mi cuenta» when neither has any. (A row says when it ended and not when it was last played, so "the last one played" cannot be told of one under way.)
- **D11. The month** is 7 squares a row from day 1, not by weekdays: always five rows, and the date is in the corner of each. Digits in the ink of the paper's text. The stamp is the mile; blue and "90" for a landing; three dots for one under way; a dash for one that has no result. Small marks differ in shape and not only in colour. The square with the focus is told in words in the line below, which is also what a screen reader would read. Months go back as far as there are trips, forward to this one.
- **D12. Nothing counts days in a row.** No streak, no "you missed", no reminder on the title. An empty square says something funny when looked at.

## References

- **Shattered Pixel Dungeon** (`WndDailies`, `Rankings.dailyScoreHistory`): a plain list of dates and scores with the last one that can be opened. Borrowed: that one's own days are worth a page with no server behind. Rejected: a list; a month is looked at, a list is scrolled.
- **DCSS** (`hiscores.cc`, `hiscores_print_list`; its public servers' score pages): a line of words for each game, and scores that count because the server ran the game. Borrowed: words and not only a number. Its trust is what we cannot have, and the page says so.
- **Brogue CE** (`IO.c`, `printHighScores`, the newest one lit): borrowed: one's own row stands out.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; wiki "Don't Starve Together", "Skins"): coming in day after day is paid with gifts. Rejected on purpose: a game that calls you back with a prize is a job.

## Risks / Trade-offs

- **Friends' lies.** Friends know each other.
- **A page with three things in 640×360.** One column for the two trips and one for the line over the month; four texts are measured in both languages before anything is drawn.
- **No store will use this for a while.** It costs about 90 lines and it is tried with the pretend one; without it the page would have to be opened again when Steam comes.
- **The 0 of somebody who went back days later** stays in an old table that nobody looks at.
- **Whoever loses their profile in the middle of a trip** reads that day that they started it on another computer, though there is no other. It is one day, and the page is not far from the truth.
