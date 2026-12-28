## Context

`RaftStove.advance` keeps the burning on the host. `light_by`, `burn_off` and `from_sea` call `push_now()`; the end of the burning waited for the check every `push_every_s` (0.5 s).

## Reference games

- **Shattered Pixel Dungeon** (`actors/blobs/Fire.java`), **Brogue CE** (`brogue/Time.c`, `updateEnvironment()`), **DCSS** (the clouds of `cloud.cc`): one screen and one clock, so a fire is out for whoever looks at it the moment it is out. That is what a friend expects here too.
- **Don't Starve Together** (wiki, "Campfire"): a fire dies in steps that everybody by it sees together. Borrowed: the same moment for all.

## Decisions

- **D1. The check is brought forward, not doubled.** Going out sets the check's wait to nothing, so the same few lines below decide and send. One message, as before.
- **D2. The half second stays for the rest.** What changes by itself besides the flame (the pot's heat follows it) goes in the same message, and what a player does already pushes.
- **D3. The co-op check is left as it is.** It compares the flame exactly, and now it may.
- **Solo.** One player offline is the host and has nobody to tell; the test plays it with exactly one.
