> v2. Second of the daily's ten changes, after `la-misma-suerte` (`docs/v2/README.md` has the order). Tools and one constant; nothing a player sees yet. Written on 2026-12-22 against main `1ff7d80b`.

## Why

One number gives everybody the same trip only while everybody's copy deals it the same way. Two builds of one day proved the point: of 27 islands, 6 kept their layout. Today nothing knows when that happens. `NetVersion` cannot: its stamp ignores numbers on purpose, and its version changes with every build even when no island moved.

A daily's table, a text to share and four words over the phone all need to say which islands they speak of. That is one whole number: **the series**.

## What Changes

- **A number, `Serie.NUMBER`**, that says which deal this copy makes. It goes up when a release deals otherwise than the last release did, and never for any other reason.
- **A card for each series** (`docs/release/serie.txt`): one line for each part of the deal (land, what lies on it, set pieces, people, weather, seas, loose rolls), each with a hash. A tool makes it, compares it and names the part that moved.
- **It is looked at when a release is made**, not in every pull request. Islands change every week while the game is being built, and ten open pull requests must not fight over one file.
- **Windows and the phone are asked too.** The program inside the zip makes its own card, and it has to be the one the source made.
- **A release with another series names no older copy** (`build.py --meets`), so a group always has one deal.
- **Solo:** the same; the card is made offline with no session.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `build-verification`: ADDED "The series", "The card", "Every machine deals the same".

## Impact

- New: `game/scripts/run/serie.gd` (the number and the date it was raised, nothing else), `tools/build/serie.py`, `tools/build/serie_card.gd`, `game/tests/unit/test_la_serie_solo.gd`. `docs/release/serie.txt` comes later, with the release that brings the clave (design D9).
- Changed: `game/scripts/run/run_trail.gd` (one word more in its first line), `tools/build/build.py`, `check.py`, `check_android.py`, `test_build.py`, `.github/workflows/build.yml` and `android.yml`, `docs/release/README.md` (one more box).
- About 530 lines: 290 of tools and workflows, 140 of tests, 100 of documents. No game rule changes.
