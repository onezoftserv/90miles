## Why

Since `con-otra-melodia` and the tunes that came with it, all the music of the game takes 45 MB of memory, and it waits there from the title on. A run hears one tune at a time. On a computer that costs nothing anybody notices. On a phone of 3 GB, Android closes the program that holds the most when somebody writes in the middle of a run and other programs need room, so what the game holds without using is what loses the run.

## What Changes

- On a phone, a score is read when it is asked for, and leaves the memory once nobody plays it. At any moment that is the tune that plays, and the one before it for as long as it waits for its place.
- The scores that come with no warning (a danger, the patrol's march, the boss) are in memory from the start, as every sound that is not music.
- The phone guide has the memory measured with it on three emulated phones.
- A computer holds all of it, as before.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `audio`: "A phone holds only the music it plays" is new, and "The first screen does not wait for the sounds" names that exception.

## Impact

- `PhoneMusic` (new, `game/scripts/phone/`) says which scores come and go. `SoundWarmer` leaves them for later, and `AudioManager` puts one away when the last player of it is gone.
- Nothing in the simulation, and nothing a player hears. The Windows game is the same.
