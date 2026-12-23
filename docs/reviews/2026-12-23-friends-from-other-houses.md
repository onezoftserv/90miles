# Friends from other houses, 2026-12-23

Question: two friends in different houses want to play v1, with no server of ours, no Steam and no cost. How far does a normal pair get, what stops them, and what can the game do about it?

**Method.** A small internet inside one Linux computer: each house is a network of its own behind a real router (the kernel's own address translation and firewall, and `miniupnpd` where the router opens ports for programs), with a second router above it where the house has one. Two real copies of the game play the real windows: host, press, copy, paste, wait. The tool is `tools/net/two_homes.py`, and it runs again with one command. How common each house is comes from published measurements, linked below. **No two real houses were tried**: that is item 1 of [PLAYTEST.md](../PLAYTEST.md).

## The answer

- **Before:** a friend outside got in only if the host's router opened the port when asked, or somebody opened it by hand. That is about one pair in three.
- **Now** (`toc-toc`): when the invitation is not enough, the friend's game writes a message, "Toc, toc", and the host pastes it. Both games then call each other at the same moment, and each router takes the other's call for an answer to its own. Nothing is opened, nobody in between is asked. By the same rough sum, about three pairs in four get in.
- **What is left:** a house whose company shares one address among many homes *and* deals out port numbers at random, or mobile data, with a friend whose router opens nothing. For them the guide has one honest recipe.

These two shares are a rough sum from old measurements, not a promise: see "How the shares were worked out". What was measured is which kinds of house get in with which.

## Step by step, a normal pair

| step | before | now |
|---|---|---|
| Windows asks whether to let the game through | "Cancel" shut everybody out, and the window still said "Abierto" | the window says that Windows shuts them out and has a button to the page where it is changed |
| The host asks the router | found only the router of the network the system prefers, so with a VPN on it found none | looks in the house's own network first |
| The router does not answer or says no | five steps by hand | "there is another way": the address, the invitation, and "Toc, toc" |
| The router is behind another one | "your company shares an address: let another friend host", also to somebody with two routers at home | says what it knows, and that there is another way |
| The friend pastes the invitation and nobody answers | ten seconds, and advice about the router | ten seconds, and the button "Toc, toc" |
| The friend loses the line and comes back | worked only where the door was open | works by the same way it came in, with nothing sent again |

## Every kind of house with every other

"Yes" is with the invitation alone, "toc" with "Toc, toc". Times are from the paste to being inside.

| the host's house \ the friend's | opens when asked | does not open | two routers | shared, ports at random | shared, ports kept | mobile data |
|---|---|---|---|---|---|---|
| **opens when asked** | yes, 2.2 s | yes, 2.0 s | yes, 2.2 s | yes, 2.2 s | yes, 1.7 s | yes, 1.6 s |
| **opened by hand** | yes, 2.9 s | yes, 2.3 s | yes, 1.9 s | yes, 1.5 s | yes, 4.9 s | yes, 3.1 s |
| **does not open** | toc, 0.5 s | toc, 0.9 s | toc, 0.9 s | **no** | toc, 0.7 s | **no** |
| **opens, Windows says no** | toc, 0.7 s | toc, 0.7 s | toc, 0.8 s | **no** | toc, 0.7 s | **no** |
| **two routers** | toc, 1.2 s | toc, 0.5 s | toc, 0.6 s | **no** | toc, 0.5 s | **no** |
| **two routers, both open** | toc, 1.1 s | toc, 0.8 s | toc, 0.5 s | **no** | toc, 0.9 s | **no** |
| **shared, ports at random** | toc, 1.0 s | **no** | **no** | **no** | **no** | **no** |
| **shared, ports kept** | toc, 1.1 s | toc, 0.6 s | toc, 0.7 s | **no** | toc, 0.7 s | **no** |
| **mobile data** | toc, 0.8 s | **no** | **no** | **no** | **no** | **no** |

- **It takes one good house, or two ordinary ones.** One router that opens is enough, at either end: a host behind a shared address can receive a friend whose router opens, which no port rule in the host's house could do.
- **Two routers in a row do no harm** to "Toc, toc". They only stop the port from being opened.
- **A Windows that was told no** lets nobody in with the invitation, and still lets in whoever the game called first. The lab plays that rule with Linux's firewall. A real one was asked too (Windows Server 2025, 2026-12-23): with a rule against the program and the program only listening, none of the other house's calls came in; once the program called first, 25 of 25 answers did. In the same place the game read the firewall's rules right in all four cases, in about 30 ms, and without being administrator. `.github/workflows/windows-wall.yml` asks again whenever that part of the game changes, and turns red if the answer does. A home Windows 11 was not tried.
- **IPv6** was tried apart, on an emulated computer, because this one has none: four pairs of homes that both have IPv6, behind a shared address or an address of their own, all got in within two seconds with the call, and the two pairs tried without it did not. The message carries each house's IPv6, so nobody reads one out.
- **After a cut**, every pair that had got in got in again, in about half a second. The cut is a real one: the friend's cable is pulled for five seconds, so nobody says goodbye, and the first try to come back is made while it is still out. The first version of "Toc, toc" failed here: the host still held the old connection from that very port, and its goodbye to the old one threw the new one out.
- **A router that answers strangers** ("nobody here") instead of dropping what they send is a house apart. As a friend's router it does no harm. As the host's, it first let nobody in: it remembers the friend, who has been calling since they copied the message, and then gives the host's own call another port. Now the two games go quiet for a moment every two minutes, by the clock, and the host's calls first. Such a host got in a friend behind a router that does not open in 109 s, behind two routers in 79 s and behind a shared address that keeps the ports in 121 s. When both routers are like that there is no way.

## What the houses are like

| what | how common | source |
|---|---|---|
| Routers with "open a port when asked" (UPnP) turned on | it answered in 40 % of tests from homes (2016); on in 76 % of 46,614 routers whose owners ran a scanner (2019). Nothing newer was found | [Richter and others](https://arxiv.org/abs/1605.05606), [Trend Micro](https://www.trendmicro.com/en_us/research/19/c/upnp-enabled-connected-devices-in-home-unpatched-known-vulnerabilities.html) |
| The router that answered was itself behind another | 17 % of those (2016) | the same |
| Routers that wait for a tick in their own page | FRITZ!Box, for each computer ("Permit independent port sharing"); some TP-Link models | [FRITZ!](https://uk.fritz.com/service/knowledge-base/dok/FRITZ-Box-4050/894_Setting-up-automatic-port-sharing-in-the-FRITZ-Box/), [TP-Link](https://www.tp-link.com/us/support/faq/4624/) |
| Companies that never do it | AT&T says its gateways have no UPnP; T-Mobile Home Internet has no port forwarding at all | [AT&T](https://forums.att.com/conversations/att-internet-features/att-fiber-gateway-moderate-nat-type-upnp-not-supported-xbox-series-s/633b9ca9013ba90af0), [T-Mobile](https://www.t-mobile.com/support/home-internet/connect) |
| Traffic from addresses shared by many homes | Europe 23 %, North America 29 %, South America 50 % (2025). It counts traffic, phones included, and not homes; nobody publishes homes | [arXiv 2608.06517](https://arxiv.org/abs/2608.06517) |
| Companies that share addresses at home | Starlink's home plans; Digi in Spain unless one pays 1 euro a month; most of the new fibre companies in the United Kingdom | [Starlink](https://natchecker.com/blog/starlink-port-forwarding), [Digi](https://natchecker.com/es/blog/cgnat-digi), [UK](https://broadbandswitch.uk/insights/cgnat-by-provider-uk/) |
| Home routers that keep the port number on the way out, which "Toc, toc" needs | 22 of 23 models (2025); more than 92 % of sessions, by a loose rule (2016) | [lab test](https://thomasez.folk.ntnu.no/itc36/itc2025-final4.pdf), [Richter](https://arxiv.org/abs/1605.05606) |
| Companies with shared addresses that keep it | 41 % at home, 28 % on mobile (2016) | Richter |
| Mobile networks that share addresses | more than 92 % (2016) | Richter |
| IPv6 | about half of Google's users (April 2026) | [APNIC](https://blog.apnic.net/2026/04/28/google-hits-50-ipv6) |
| Homes that take a stranger's IPv6 call | 2 of 10 routers as they come (2023), so the call is needed there too | [Keller and others](https://eric-keller.github.io/papers/2023/ipv6-NAT-csur2023.pdf) |
| Calling each other at once, with somebody in between to say when | works in about 70 % of 4.4 million tries (2022), and its authors think that is high. Nobody has published it for two people who arrange it by chat | [arXiv 2604.12484](https://arxiv.org/abs/2604.12484) |

On Windows ([Microsoft](https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules)): it asks once. "Cancel" writes rules against the game, for any port, and it does not ask again while they are there. They win over any rule in favour, so opening 7777 in Windows by hand does not help. They belong to the folder the game is in: a new version in a new folder is asked about again. Somebody without administrator rights gets those rules whichever button they press. Windows 11 takes a new network for a public one, so both boxes have to be ticked. Other antivirus programs decide without asking, and the game cannot see that.

### How the shares were worked out

A pair gets in when either router opens and has an address of its own, or when both keep their port numbers. In the 2016 tests 40 % of routers answered and 83 % of those had their own address: one in three, which is the most the invitation alone gives (nobody checked that the port really opened). For "Toc, toc", with 23 to 50 % of homes behind a shared address, 92 % of home routers and 41 % of companies keeping the number, the sum gives 67 to 79 pairs in a hundred, and 75 to 85 if half the homes have IPv6. With a friend on mobile data, about 45. Every one of those inputs is old, counts something slightly different (networks, sessions, traffic), and takes the houses of two friends for unrelated. So read "about one in three" and "about three in four", and nothing finer. The first evening between real houses is worth more than this paragraph.

## What other games do

Read, not played. Terraria, Valheim, Factorio, Project Zomboid, Barotrauma and Stardew Valley ask the router or explain the port by hand, and then lean on a store's relay (Steam, GOG, PlayFab) or a server of their own. Don't Starve Together does the same through Klei. Factorio asks two servers of its own "what is my address?" and compares the answers. None of those read tells the host beforehand whether friends can get in; Project Zomboid tells the friend, once inside. None of them does it without a service, because they have one.

## A plan that is not built: asking a public service for the address

The step that is easiest to get wrong is "search the web for what is my IP". A public STUN server answers that question, and would help some pairs besides. **Nothing of this is in the game.** It sends something to an outside company, so it waits for a yes.

- **What it sends:** one UDP packet of 20 bytes: its type, its length, a fixed number and twelve random bytes. No name, no game, no player. The company sees the home's address and the hour, as any web page does. The answer says from which address and port the packet arrived.
- **To whom:** Cloudflare (`stun.cloudflare.com`, port 3478), whose documentation calls it ["free and unlimited"](https://github.com/cloudflare/cloudflare-docs/blob/production/src/content/docs/realtime/turn/faq.mdx). No statement of privacy for this service alone was found. Google's servers are widely used, but no published permission was found, so they are left out.
- **When:** only on the press that already asks the router ("Abrir por internet", "Preguntarle a mi router"), with a line that says who else is asked. Never by itself.
- **Cost:** none, no account, no key. If it disappears one day, the player searches the web as now.
- **What it would add:** the address is written without a web search for whoever's router does not say it, and the port number as it is seen outside. A company that changes the number but keeps the new one for each program (roughly half of those that share addresses, and a third of the mobile ones) stops being a wall. By the same rough sum, about nine pairs in ten instead of three in four, and with a friend on mobile data about seven in ten instead of not quite half.
- **What it would not add:** companies that deal another number for each house they speak to. Only a relay helps there: Steam's, in v2.
- **How:** the friend's side is simple, because the game asks from the same port it waits at. The host's port is held by the game's own network library, which does not pass such an answer on, so the question has to go out just before the port starts listening: on the press the lobby would close and open its port again, which nobody notices while the host is alone. Whether real routers keep the same number across that swap was not tried.
- **Recommendation:** build it if the first try between two real houses shows people stuck at "cuál es mi IP", or a pair with ordinary homes that does not get in.

## What nobody knows yet

- How any of this goes in a real house, on a real shop router, through a real company's shared address. Every "in" above is between Linux routers.
- How many shop routers answer a stranger instead of dropping the packet, which decides whether a pair gets in at once or within three minutes.
- Lines in Cuba: no figure was found for shared addresses, routers or IPv6 there.

## Left out, with the reason

- **A relay or a meeting server.** It costs money or an account, and a game sold once cannot promise to keep one running. Steam gives both in v2.
- **Epic's service** needs no login from players, but a registration, keys inside the game and an identifier for each computer at Epic. For v1 that is a bigger promise than the problem.
- **A virtual network program inside the game.** Players can use one of their own, and the guide names the simplest found: Radmin VPN is free, for Windows, asks for a network name and a password and no account, and its maker says it goes [through a relay when there is no direct way](https://www.radmin-vpn.com/help/). Tailscale works too, with an account for each friend. Each has its own rules about who may use it. The game was not tried through either; it shows the address they give under "Si no entran con esa".
- **Guessing ports by the thousand.** It looks like an attack and still fails often.
