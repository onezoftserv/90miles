# Design: toc-toc

## References
- **Shattered Pixel Dungeon, Brogue CE:** no co-op, nothing to compare.
- **DCSS** (`webserver/webtiles/ws_handler.py`): everybody plays on public servers, so no player's router matters. Rejected: it needs a server somebody runs.
- **Don't Starve Together** (wiki pages "Don't Starve Together" and "Dedicated Server", `docs/REFERENCE_DST.md`): the store's service introduces the two houses and relays what cannot meet. Borrowed: both houses are made to call at once, which is what such a service arranges. Rejected for v1: the service. Here the two friends arrange it themselves, with the chat they already have open.

## What stops a normal pair
Measured in a small internet of Linux namespaces with real routers (`tools/net/two_homes.py`) and read up in `docs/reviews/2026-12-23-friends-from-other-houses.md`.

1. Before this change a friend outside got in where the router opened the port when asked, or somebody opened it by hand, and nowhere else.
2. With this change a pair gets in when **one** of the two routers opens a port, or when **neither** changes the port numbers on the way out (home routers keep them in more than nine houses of ten), or when both have IPv6.
3. What is left: a company that shares one address among houses and also deals port numbers at random, or mobile data, with a friend whose router opens nothing and with no IPv6 on one side.
4. Which two houses meet, all of them tried with all of them, is the table in that review.

## Decisions
1. **The friend's answer goes back by the same chat.** Calling needs both addresses, and only the friend knows theirs. The invitation already travels by chat, so one more message costs the least. A code shorter than an address would need a server to look it up.
2. **It is offered when the plain way failed, not before.** In a house that opens, one message is enough. Ten seconds of waiting tell which house it is.
3. **The friend's port is a port of its own, chosen at random between 20000 and 39999.** Two friends in one house never ask their router for the same one. The host's is the port the game listens on: a call from any other would open the wrong door.
4. **The friend joins where the call was heard, not where it was announced.** A router that changes the host's port shows it only then. This is why a friend whose router opens can join a host whose company changes ports.
5. **A secret of four bytes in each message.** Anybody can throw packets at a port. Only one with the secret is taken for the host, and nothing else in the packet is read.
6. **The packets begin with `FF FF`.** ENet reads that as a peer number nobody has and drops it, so a late call that reaches the game itself does nothing. ENet passes no unknown packet on, so the host's side needs no reading at all.
7. **The host goes on calling, every 8 s, while the session lasts.** Company routers forget a silent line in as little as 10 s (35 s is the middle one). This is what lets a friend who lost the line come back within the 90 s their body waits, with nothing sent again. The rejoin goes out by the same port, and "Conectar" does too while the body waits, because the first try often comes before the network is back.
   - The same port has a price. After a real cut the host still holds the old connection, at the very address and port the new one comes from, and ENet tells the two apart by a number that is 0 in both. The host's goodbye to the old one then threw the new one out, every time (played in the small internet by pulling the cable). So when a connection arrives, the host drops any older one from that address and port without sending a word.
   - Whether a friend is in is asked of the game's own connections each time, not remembered. A friend who left, or whom the game turned away, may send the same message again, and then their house is called again.
8. **Every two minutes the host's side has the first word.** The friend's game calls from the moment the message is copied, so its packets reach the host's router before the host has called. Most routers drop them and forget. A router that answers them ("nobody here") remembers who wrote for 30 s, and then the host's own call to that place cannot keep its port, so the friend's router takes it for a stranger's. Found by adding that house to the small internet: nobody got in. Neither game can tell, and they cannot talk to each other yet, but both have a clock. So at the start of every even minute both go quiet, at 38 s the host calls, at 46 s the friend. It holds with clocks up to 8 s apart. A pasted message is called at once all the same, so in ordinary houses nothing waits. It goes on for as long as nobody came in from that house, also after the host's window has said that nobody answers.
9. **The word is letters and figures only, in capitals, with a check at the end.** Chats turn `:100:` into a picture, cut long lines and add an hour in front, so blanks and line breaks inside the word are skipped. The letters leave out I, L, O and U for whoever types it. The invitation keeps the address in plain figures too, so an older copy of the game and a curious person still read it.
10. **IPv6 only here.** A home's IPv6 is shut to whoever was not called, like the rest, and most people cannot read theirs aloud. In a word they do not have to. Only addresses that work across the internet go in (2000::/3 without the two kinds that wrap an IPv4), four at most, and no VPN's. A word that names any other place, which only somebody writing it by hand could make, is taken for no word: it would choose where the player's computer sends. The host's word is kept beside the address the join screen remembers, so another evening IPv6 still counts.
11. **The friend's router is asked too, on its own press,** which says what it will do. The owner's rule for the host holds for the friend: never unasked, closed with the game. A friend who came in by a port their router opened has it asked for again when they come back to the same game, since that press was for that game.
12. **A router's address is kept even when it opens nothing.** It saves the web search in the houses where the router answers and refuses.
13. **The router is looked for on this computer's home network.** Godot searches only the network the system prefers, and with a VPN on that is not the house's. The house's networks are tried in order, two at most, because each one without a router costs 6 s.
14. **The window says "behind another router" and not "your company shares an address".** From inside, the company's box in the living room and an address shared by a neighbourhood look the same. The old line blamed the company in both.
15. **What Windows does is read, not guessed.** The firewall's rules are in the registry as text, the same in every language. `reg query` reads them in a moment on a thread, without the administrator. PowerShell takes seconds and `netsh` answers in the computer's language. A rule against the game is only believed when it is for this very program, inbound, active, and for UDP or everything. If anything else happens, nothing is said.
16. **The button opens Windows' own firewall page** (`windowsdefender://network/`, the address Microsoft uses in its own help). The game changes no rule: that would need the administrator, and it is the player's wall.
17. **Solo:** nothing of this exists without hosting or joining. Tests hold it.

## Rejected
- **Asking a public service for one's own address (STUN, a web page).** It would save the web search and help two companies' networks that keep one number for each program. It sends the player's address to somebody, on every press. The plan for it, with what it would send and to whom, is in the review. Nothing is built.
- **A relay, or a server that introduces the two.** Outside v1's rules (no server, no cost). Steam does both in v2.
- **Trying the host's own public address from inside the host's house.** Only a quarter of routers answer that, and silence proves nothing.
- **NAT-PMP and PCP beside UPnP.** No evidence of houses that have them and not UPnP.
- **Telling two routers at home from a shared address by reading the router's own page.** It would need parsing each maker's XML, and the advice is the same: go on to "Toc, toc".
- **Opening ports at random on both sides until two meet.** It takes thousands of packets, companies take it for an attack, and it still fails often.

## Limits
- Tried between Linux routers, never between two real houses. `docs/PLAYTEST.md` asks for it.
- That a Windows rule against the game lets in the answer to a call the game made follows from Microsoft's documents (an answer belongs to its call), but they do not say it in so many words. The check "Windows' wall" asked a real one on 2026-12-23 (Windows Server 2025): it does, 25 answers of 25, and the game reads the rules without the administrator. A home Windows 11 was not tried (`docs/PLAYTEST.md`, item 19).
- Two houses whose routers both answer strangers do not meet: each of them would have to call first. How many shop routers do that is not known.
- The friend needs their public IPv4. A page that shows only the long IPv6 is refused with the reason.
- Both have to be there within ten minutes of each other. The message itself, the friend's window and the guide say so.
