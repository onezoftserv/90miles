## Why

Every lost run ends on the same screen, and that screen talked over itself. The first prizes were plucked while the picture was still black and the bells of the death still rang. The falling tune came down on top of them. A higher level had the big fanfare, and only a lost run ever raises a level, so the game cheered every one of them, sometimes in the first black frame. A record was cheered over those same bells.

Other screens had smaller faults. When a host called everybody to another trip, the friends were heard to sit down at once, also those who were still reading how it went. As they really sat down, one heard a syllable of talk. A name for the raft that cannot be paid for clicked like a yes. A pencil was heard while nobody wrote. And the map was folded a moment after the button that folded it.

## What Changes

- **After a death, one thing at a time**: the bells, then the cheer of a record, then what was won, row by row, then the level, then the tune.
- **The level is a step up** from the last prize, and no fanfare.
- **A press that brings the rest out at once** (`siempre-a-la-vista`) is heard once, and the level and the tune still wait for the bells.
- **A cut line is no lost run** for whoever was alive: no falling tune. Their run may go on.
- **A record is cheered when it is seen**: the little raft gets to its mile no sooner than the bells end.
- **In a rematch a friend sits down when they come to the boat**, on the host's screen and on their own. Whoever goes home without sitting down leaves no chair.
- **A name one cannot pay for is refused**, as a boost beside it is.
- **Papers sound as they are drawn**: a leaf that turns is a leaf, words over a picture are no pencil, the libreta shuts, and the map folds once.
- No new sound: all of it is in the bank.

## Impact

- Specs: `audio`.
- Code: `SummaryScreen` and `JourneyStrip` (when each thing comes), `MenuSounds` and its numbers (the level, the tune, the seats, the papers), `ScreenFade.hides`, `BalsaPage`, `GameShell` (when somebody last died, and "Al bote"), and three things to read: `RunSummary.bells_s`, `LobbyScreen.seated` and `LibretaEnding.leaves_turned`. Nothing in the simulation changes, and nothing new is sent.
