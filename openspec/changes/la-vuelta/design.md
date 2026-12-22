## Decisions

- **D1. Wake the dropped sleeper**, rather than dividing the countdown by the time scale. The weather-daynight spec already says a disconnected player "is counted and is not asleep"; the code did not. One rule fixes both the pace and the seat.
- **D2. Rebind riders on `player_rebound`**, as the crossing, the routes and the travel already do. Rejected: storing the rider's stable player id, which every reader of `riders` would have to translate.
- **D3. The offer travels to one peer.** `heard` lives on the host; only the player who heard it needs the prompt. A player who rejoins hears the offer again, since the host keeps it under the old peer id, so nothing is resent.
- **D4. At sea means launched.** `left_island` is set when a crossing ends; `CoopSession.has_left` is true from the launch, and it is what the rest and the dominoes already ask.

## References

- **Don't Starve Together, [Sleeping](https://dontstarve.wiki.gg/wiki/Sleeping)**: the night there never speeds up in co-op, so a dropped sleeper costs nobody; ours does, hence D1.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: single player, no dropped connection; nothing borrowed.
