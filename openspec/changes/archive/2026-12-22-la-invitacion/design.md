# Design: la-invitacion

## References

- **Shattered Pixel Dungeon, Brogue CE:** no co-op and no joining to compare with.
- **DCSS** (`webserver/webtiles/ws_handler.py`): players meet on public servers, so joining is opening a web page. Rejected: it needs a server somebody runs.
- **Don't Starve Together** (wiki pages "Don't Starve Together" and "Dedicated Server", and `docs/REFERENCE_DST.md`): a direct connection first, then help through the router, then a relay; and games only the host's friends can join. Borrowed: inviting friends by hand comes before any public list. Its help through the router and its relay are for the owner to decide (`docs/reviews/2026-12-22-playing-from-another-house.md`).

## Decisions

1. **The invitation is a plain sentence, not a code.** It can be read, sent by any chat and typed by hand. The join screen looks for the last whole IPv4 in what was pasted, so a chat's own hour and name around it do no harm, and a version ("0.1.863") is no address.
2. **The clipboard is read only when "Pegar" is pressed.** It may hold anything, so the game never looks on its own.
3. **The host writes the public address.** The game cannot learn it without asking an outside service or the router. It is kept in the settings file and leaves the computer only in the invitation the host copies.
4. **No automatic port opening (UPnP) here.** It was ruled out on 2026-11-05. It would remove both steps on many routers, so it has been put to the owner again and is not part of this change.
5. **The reason for a silence comes from the address.** A private address unlike any of this computer's can never answer. Two houses can use the same numbers, so when they are alike the line also mentions being in different houses.
6. **IPv6 is refused in the invitation window**, because the steps open an IPv4 port. Joining by a typed IPv6 still works.
7. **The port written wins**, for a router that maps another one outside.

## Limits

- The game cannot tell the host whether the port is really open: only someone outside could.
- Some internet companies share one address among clients. Nobody can host from there with a port; the window says to let a friend host.
