# Playing from another house: the options

**Later:** [Friends from other houses](2026-12-23-friends-from-other-houses.md) (2026-12-23) says what was built after this (`toc-toc`), what stops a pair and how often.

Written 2026-12-22 with `la-invitacion`, before `abrir-por-internet` built the first option. Then the host opened UDP port 7777 on their router by hand, and the game explained how. That works for a patient host whose internet company gives them an address of their own. It cannot work where the company shares one address among clients. These are the ways to do without it. Prices and limits are as their pages said in December 2026 and were not tried.

| Option | What the players do | What it asks of you | Works with a shared address |
| --- | --- | --- | --- |
| Ask the router (UPnP), built into Godot | Press one button | Nothing: no account, no cost. Chosen by the owner on 2026-12-22 and built (`abrir-por-internet`) | No |
| Steam | Invite through Steam; everyone needs Steam | A Steam page, $100 once a game | Yes, Valve relays |
| Epic Online Services | Pick a lobby or type a code | Registering the game on Epic's developer portal and a community plugin (MIT), which has an anonymous sign-in | Not confirmed: the plugin's page does not mention relays |
| noray (open source) | Type a short code | Running one small server and paying for it | Yes, it falls back to a relay |
| NodeTunnel (open source, beta) | Type a short code | Registering on its site to use the free relay, or running your own | Yes, everything is relayed |
| Tailscale or ZeroTier | Everyone installs it and joins the same network, then uses the "same house" address | Nothing: it is the players' own choice | Yes |

## Recommendation

1. The router button first: it costs nothing, depends on nobody, and leaves the steps by hand for the rest.
2. If the game goes to Steam, Steam's own invitations replace all of this. The game's network layer already has a place for it (`NetBackend`).
3. Until then, a group that cannot get in can use Tailscale with today's game: the address it gives works on the join screen.

## Sources

- [Godot multiplayer without a server](https://ziva.sh/blogs/godot-multiplayer-without-server) (Steam, Epic, noray, Tailscale; written by a company that sells a relay)
- [NodeTunnel](https://store.godotengine.org/asset/androodev/nodetunnel/)
- [Epic plugin for Godot](https://github.com/3ddelano/epic-online-services-godot)
- [noray](https://foxssake.github.io/netfox/netfox.noray/guides/noray)
- [Godot's UPNP class](https://docs.godotengine.org/en/stable/classes/class_upnp.html)
