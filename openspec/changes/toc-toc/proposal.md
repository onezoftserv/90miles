# Proposal: toc-toc

## Why
Two friends in different houses depend on one router letting the game in. The host's button asks it, and that covers the routers that listen to programs. For the rest there were only steps by hand, or "let a friend host". A small internet built for this change, with real router software and real copies of the game, showed how far that goes: of eight kinds of house, a friend got into two. It also showed the window saying something untrue in three of them: "open" while Windows shut the door, and "your company shares an address" to somebody with two routers at home.

There is a way in that opens nothing in anybody's router. A router lets in the answer to whoever its own house has called. If both games call each other at once, each router takes the other's call for an answer. It needs no server and no service, only that each player tells the other where they live, and they are already sending each other an invitation.

## What Changes
- When nobody answers at a public address, the friend's join screen offers "Toc, toc". The friend copies a message, sends it back to the host, and waits there. The host pastes it in "Desde otra casa" and the friend comes in.
- The friend's game asks the friend's router too, on a press. If either of the two routers opens, or neither changes the ports, the friend gets in.
- Homes with IPv6 also call each other over it, which gets past an IPv4 address shared by many homes.
- The host's window stops saying what it cannot know: a router behind another is said to be that, and on Windows the game reads whether the firewall shuts it out and says so, with a button to the page that changes it.
- The router is looked for through this computer's home network first, so a VPN or a virtual machine does not hide it.
- The player's guide has the new way, and one honest recipe for the pairs that still cannot.

## Capabilities

### Modified Capabilities
- `net-platform`: "Both ends call", "What a message says about a house", "Opening the router's port", "Failure reasons", "Join timeout".
- `ui-shell`: "Toc, toc", "Opening the game to the internet", "Inviting from another house".

## Impact
`game/scripts/net/` (house_note, friend_door, host_calls, windows_door, enet_backend, net_backend, net_peers, net_join_target, router_port), `net_manager.gd` (how long a join may wait), `invite_screen`, `join_screen`, a new `toc_toc_screen`, failure lines, English menu lines, the player's guide, tests, and `tools/net/two_homes.py`, the small internet. Solo and games in one house are unchanged. No outside service is asked anything.
