# Design: mira-pa-lla

## References

- **Shattered Pixel Dungeon, Brogue CE, DCSS:** one player each, so nobody to point for. DCSS (`crawl-ref/source/directn.cc`) names what lies under its cursor; borrowed as an idea: a mark says the name of the thing.
- **Don't Starve Together** (wiki page "Ghost Characters" and `docs/REFERENCE_DST.md`): players talk by typed or spoken chat, and ghosts nudge. Our notes record no way to mark a place. Rejected: typing, which a gamepad does badly in real time.

## Decisions

1. **The same button.** A new action would need a key, a gamepad button (none is free) and a line to teach it. Under 0.2 s it points; held, the wheel opens. With "Un toque en vez de mantener la tecla" on, two quick presses point and one opens the wheel.
2. **Only the spot is sent.** Each peer names what it sees there, in its own language, with the words of its own prompts. A concealed item, or a creature waiting hidden, is never named, so a mark cannot be used to search.
3. **The host checks it:** alive, ashore, within 24 tiles (just past the corner of the view), and inside the limit the phrases already have.
4. **A gamepad has no pointer:** it takes the nearest thing where the walk stick leans, or nearest the player with the stick at rest.
5. **A mark follows a creature** that walks, for its 6 s.
6. **Ashore only for now.** The crossing's warnings are being reworked, and a mark there would compete with them.
