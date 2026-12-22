## Why

An ending is where a run says it noticed what the player did. A run meets one to four companions, and most of the endings forgot them. In *Los que llegamos*, the ending of nearly every party that lost somebody, Papo, Dayana, El Chino, Marisol, Yusnavy and Tania land and are never mentioned. In *El Niño* only Ramón shows. A lone survivor's *Solo* remembers Tania and Yunior and none of the other eight. On the cutter's deck only Ramón, and Yunior with his phone charged, exist (`docs/reviews/2026-12-22-companions-quests-endings-review.md`, finding 3).

## What Changes

- Every companion who arrives has a page in *Los que llegamos* and in *El Niño*, not only in *Todos*.
- A lone survivor who lost a companion has a page about them in *Solo*, in a new `alone` slot after the call home.
- Every companion aboard when the cutter wins has a page on its deck in *Devuelto*.
- A test reads the shipped companions, so the next one cannot ship without its pages.

## Impact

- Specs: `endings-progression`.
- Data only: `resources/npcs/*.tres` (roles), `resources/dialogue/*_talk.tres` (lines), `ending_solo.tres` (slot).
