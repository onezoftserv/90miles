# Design: cuenta-regresiva

## References

- **Brogue CE** `IO.c` `printProgressBar` (the sidebar's bars, used for a status's turns left beside the health bar): borrowed: a status shows how much of it is left as a bar that empties.
- **Shattered Pixel Dungeon** `actors/buffs/Buff.java` `iconFadePercent` (a buff's icon fades as its time runs out, each buff giving its own full length): borrowed: each status counts against its own length, so poison, with no fixed length, keeps the length its dose gave. Rejected: fading the icon, since our rows already have a bar.
- **DCSS** `l-you.cc` `poison_survival` (whether the poison left will kill): rejected for now: the health still to be lost on the Salud bar is a separate follow-up, and our status drains never take the last point.
- **Don't Starve Together** (wiki "Status Effects"): timed effects show their time on the badge. Nothing taken beyond the idea.

## Decisions

- D1. Plain synced floats beside `bleeding_left_s` and `burn_left_s`, written in the same place, so the host's single count-down stays the only source and clients only read.
- D2. `poison_span_s` is set only by `start_draining_status`, the one place a dose's time is given, and cleared when poison ends. `set_status(POISON, true)` with no time is "until cured" and keeps a full bar.
- D3. `MetersHud.time_fill` is full when there is no time to count (none synced yet, or until cured), so a row never shows empty while its status is on.
