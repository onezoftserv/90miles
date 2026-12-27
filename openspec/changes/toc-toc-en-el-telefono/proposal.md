## Why

`toc-toc` lets two friends in different houses in, and its windows already fit a finger. But a phone has two habits a computer has not: it stops a game that is out of sight, and it puts out the screen of one that nobody touches. A friend who sends the message has to leave the game to do it, and then waits for as long as ten minutes without touching a thing. After three, the phone went dark, and nobody answered the host's call.

## What Changes

On a phone alone:

- While a friend waits to be let in, the screen stays lit, as in a lobby. "Volver" ends that.
- The steps speak of sending and not of copying, and say to come back to the game: out of sight it answers nobody.
- They also say what a phone meets there and a computer does not: that it can take a minute when the host has pasted the message already, and, with no Wi-Fi, that by the phone's own data one seldom gets in. The button that asks the router is away until there is one.
- The first back while the host is waited for says that leaving makes the message useless, and the second leaves. "Volver" leaves at once.
- A friend who came in by "Toc, toc" and was called away from the game goes back the same way, and if the first try comes too soon the join screen says to press again and not to send another message.
- "Tus datos", the privacy page and the two texts for Google Play say what the message carries, that a guest's game asks its own router too, and that there is another way in where a router refuses.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `phone-play`: "Knocking from a phone" is new.

## Impact

- `PhoneFrame` (what keeps the screen lit, and the look at the network), `TocTocScreen`, `PhoneNet`, `GameShell.is_joining` and `join_again`, `PhoneWords`, `PhonePrivacy`, `docs/release/privacy.md`, `play.es.md`, `play.en.md`. On a computer nothing changes.
