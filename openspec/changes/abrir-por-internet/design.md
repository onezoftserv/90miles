# Design: abrir-por-internet

## References
- **Shattered Pixel Dungeon, Brogue CE:** no co-op, nothing to compare.
- **DCSS** (`webserver/webtiles/ws_handler.py`): play is on public servers, so no player opens a port. Rejected: it needs a server somebody runs.
- **Don't Starve Together** (wiki pages "Don't Starve Together" and "Dedicated Server", `docs/REFERENCE_DST.md`): it helps a host through the router before it relays. Borrowed: the game asks the router itself. Rejected: doing it unasked. Here it takes a press each time, because it opens a door in somebody's house.

## Decisions
1. **Godot's own `UPNP`.** No plugin and no account.
2. **The last press wins.** `RouterPort` holds what the host wants and what the router has. One question at a time runs on a thread, because a router can take seconds, and `poll()` brings the two together. Closing while the router is still answering closes it as soon as it has answered.
3. **Only the game's UDP port, for two hours, renewed every 50 minutes.** A game that crashes leaves nothing open for long. Some routers only open a port for good, and there it is opened so and closed on leaving.
4. **A port another computer of the house has is not taken from it:** the next outside ports are tried, five in all, and the invitation carries the one given.
5. **A router whose own address is not public opens nothing.** Nobody outside could reach it, so the window says that a friend should host. Godot does not call such a router a gateway and marks it as disconnected, so that mark is read too.
6. **A no is not asked again by itself.** The host may press again.
7. **The port stays open when the window closes,** and closes with the game (`NetBackend.leave`, `quit`).
8. **The backend offers it** (`NetBackend.router_port()`), so a platform whose friends need no port has no button.

## Limits
- The router saying yes is not proof that a friend gets in: a firewall on the computer or a second router can still stop them. Only someone outside can tell.
- Tried against a stand-in router on this machine, which Godot's real UPnP client spoke to: opened for two hours, opened for good, a shared address and no router at all. The search by multicast, and a real router, were not tried; `docs/PLAYTEST.md` asks for it.
- With no router the answer takes about 6 s. Quitting in those seconds waits for it, so that nothing is left open.
- A crash on a router that only opens ports for good leaves the port open, leading to a game that is no longer there, until the next time the port is opened and closed.
