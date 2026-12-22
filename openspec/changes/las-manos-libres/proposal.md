# las-manos-libres: free hands are told a job

## Why
The crossing review (docs/reviews/2026-12-22-crossing-review.md, finding 2) found riders with nothing asked of them 77 to 79% of the time on short and middle crossings, with quiet spells of up to 107 s, and with four aboard most of the crew at once. There are jobs for them. The watch at the bow calls rocks, fins and squalls 2 s sooner for everyone, and a hand line at the stern brings fish. The game never says so: the watch is a 5-pixel square on the deck with no prompt and no words until somebody happens to stand on it for 2 s, and the line's prompt shows only to whoever is already at the stern.

## What Changes
- A rider who has stood aboard with free hands and an empty line row for 8 s is told one job nobody is at, for 5 s: the watch, or the line if they carry one.
- Once a crossing for each job, and no more in that sitting once they have done it.
- Riders start from different jobs by their place in the crew.
- The bow's mark opens a ring while the row names it.

## Impact
- `crossing_jobs.gd` (new), `crossing_hud.gd`, `crossing_hazards.gd`, `crossing_text.gd/.tres`.
- Spec: crossing.
- Drawing only, on each peer's own screen: nothing is sent and no rule or number of the sea changes.
- With exactly 1 player both jobs exist and are told the same way.
