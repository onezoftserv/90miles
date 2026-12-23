# Co-op on a bad connection, 2026-12-22

Question: friends will play from other houses, on mobile data and on slow lines. What does a player notice, what broke, and what connection does the game need?

**Method.** Two, three and four real copies of the game, with a relay between them that delays packets, makes the delay uneven, loses them in twos to fours, stops the line and cuts it (`tools/net/bad_line.py`, `tools/net/udp_relay.py`). Each copy wrote what it drew on every frame, and the tables compare that with what the host had. The moments: joining, walking, an animal that runs, picking up, eating, giving, swinging, a bite to step back from, cuts of 0.5 to 8 s, a host that freezes for 0.5 to 5 s, a crossing with a cutter's chase, landing, dropping out and coming back. No people played and no real phone was used, so this says what is on the screen and when, not whether it is fun.

## What connection the game needs

**Pleasant with a ping of up to about 150 ms to the host, playable up to about 300.** That covers any two homes in one country, a phone on 4G, and Paris with Miami (108 ms). A phone in Cuba (148 ms measured) is at the edge of pleasant.

| | pleasant | playable | hard |
|---|---|---|---|
| ping, there and back | up to 150 ms | up to 300 ms | over 400 ms |
| how uneven the line is | up to ±50 ms | up to ±100 ms | more |
| packets lost | up to 5 % | up to 10 % | 20 %: now and then a press takes 1.5 s |
| what the friend feels | a mango is in hand 0.15 to 0.25 s after the press | 0.3 to 0.4 s | half a second and more |
| a friend's line, down / up | 0.3 / 0.05 Mbit/s | the same | |
| the host's upload, with one friend | 0.15 Mbit/s | the same | |
| the host's upload, with three friends | 1 Mbit/s | 0.5 (a full island at night asks for 0.8) | |

So: **who has the best upload should host.** One's own walking and one's own swing answer at once on every line, however bad. For comparison, Klei advises servers with a ping of 150 or below for Don't Starve Together, and a study of player experience (arXiv 2301.07788) found under 60 ms enough and over 100 "unacceptable" for a faster kind of game.

Where the limits come from: 13 more lines played with two copies, one thing made worse at a time. No line up to 200 ms one way, ±200 ms of unevenness or 20 % of loss made anything hop.

| ping, ms | 80 | 120 | 160 | 200 | 250 | 300 | 400 |
|---|---|---|---|---|---|---|---|
| pick up, press to result, ms | 150 | 183 | 232 | 283 | 333 | 377 | 485 |
| eat | 183 | 227 | 267 | 299 | 350 | 417 | 479 |
| give | 192 | 232 | 260 | 300 | 350 | 417 | 486 |
| a word said to shown | 118 | 152 | 202 | 236 | 302 | 360 | 454 |
| the friend is drawn behind the truth by | 130 | 150 | 180 | 200 | 230 | 260 | 310 |
| one's own swing | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

| at a ping of 80 ms | ±10 | ±50 | ±100 | ±200 | 5 % lost | 10 % | 20 % |
|---|---|---|---|---|---|---|---|
| pick up, press to result, ms | 150 | 192 | 300 | 433 | 150 | 150 | 133 |
| the slowest gift | 202 | 267 | 317 | 500 | 363 | 300 | 1450 |
| the friend is drawn behind the truth by | 130 | 160 | 210 | 290 | 130 | 140 | 140 |
| joining, from the button to the lobby | 1133 | 1418 | 1605 | 2067 | 1148 | 2600 | 2859 |

## What broke, and what was done

Every number is from the same moments before and after, on the lines below.

Six things broke, on good lines too. Each is a change of its own.

| what a player saw | why | after |
|---|---|---|
| **Animals ran in hops**, for everybody but the host, even in the same house: 440 to 467 hops a minute | their places came 20 times a second and were drawn as they came | none, on any line but the worst (4 a minute) (`sin-brincos`) |
| **One's own player was thrown back** 13 to 41 px (one to three tiles) after any cut of the line, half a second included, and up to 46 px after the host froze | the steps walked meanwhile were never told to the host | none of 154 cuts and stalls over six lines threw them (`donde-ibas`) |
| **Bitten after stepping away in time**: 12 of 31 clean dodges | the warning reached the friend late and their step reached the host late | 2 of 28, both on the worst line (`lo-esquivaste`) |
| **A friend on a phone walked in leaps** on the host's screen: 6.5 a minute on 4G, 28 from Cuba, 124 at the edge of signal | their steps arrive in clumps | none on 4G, 2 from Cuba, 17 at the edge of signal (`camina-parejo`) |
| **The host with a weak upload froze everybody**: 7.5 s at 500 kbit/s with three friends | the bag of each player was sent 20 times a second to each friend, and was more than half of it all | 0.07 s; the host sends 820 kbit/s in the worst hour instead of 1420 (`la-jaba-aparte`) |
| **One's own swing showed late**: 34 ms in the same house, 128 on a phone, 250 from Cuba, up to 0.9 s | the arm waited for the host's answer | the frame of the press (`golpe-al-momento`) |

After that the six changes were read four times more by somebody who had not written them. The first reading found 18 faults, most of them made by the changes themselves (a pelican whose warning went out too soon, a lamp that floated off the hand, a shark whose bite showed late). The second, of those repairs alone, found 12 smaller ones (a friend who stopped and was left with their back turned, an arm that swung at sea, a shark that gave up a step early). The third read those repairs and how it all fits the animations and sounds of the same night, and found 5 more (a soldier who stopped and was drawn with his back to a friend he was looking at, a crocodile whose snap was heard late). The fourth read how it fits what went into the game that night, and found 4 (a friend at bat in another house who never saw their own stick, a dog that slid back with its legs going). All 39 are repaired, those in the game each with a test that fails without the repair. Then the six lines were played once more on the joined game, with the same results.

## What holds

- **Joining** takes 1.0 to 2.1 s to the lobby and 1.4 to 2.3 s from the host's start to playing, on every line.
- **Trades.** A gift arrives once and whole on every line; only the wait grows.
- **The cutter's chase.** The light, the chase and its end show within 0.1 s of the host's screen, 0.6 s at the edge of a phone's signal. The warnings at sea are seconds long, so nobody is caught by the line.
- **Landing.** Both land together; whoever joined is on the sand up to a second before the host's screen is.
- **A host that stalls** 0.5 to 2 s: friends walk on and nobody is thrown. Longer, they stand still and are told, and walk again within 0.6 s of its return.
- **Dropping and coming back.** After 30 s without the host the screen says that the signal is lost. From the button to playing again: 1.3 to 3.1 s, with everything they had.
- **Four players on four different lines**: a friend's bad line shows in how that friend is drawn and in nothing else.
- **A cut** of half a second or one is not felt by who has it. In a longer one their player stands still after 2 to 2.5 s, the screen says that the signal is gone, and they walk on from there 0.2 to 0.6 s after the line is back.

## Left as it is

- A sunstroke slows a player on the host first. On the two worst lines a friend then goes back 8 to 12 px, once, as they are told.
- A dead friend who walks as a crab sees it answer their keys a ping late, and 0.1 to 0.2 s more. It is drawn evenly, nothing hunts it and nothing it does is a matter of tenths.
- Picking up, eating and giving show when the host has answered. Two friends may reach for the same mango, and it would have to be taken back in front of them.

## Known limit

- After a cut of the line, what a player pressed during it (a swing, a bite of food, a gift, a word) comes out up to about as long again after the line is back: 0.3 to 5.3 s were measured. Walking, and the key to pick up and open, are not affected. Godot's network library (ENet) doubles its wait before each new try and gives no way to cap it. Steam's transport, planned for v2, has its own, so look at it again then.

## The lines

| name | one way, ms | uneven by | lost | stops | stands for |
|---|---|---|---|---|---|
| misma-casa | 0 | 0 | 0 | | the same house |
| casa | 15 | ±5 | 0 | | two homes in one city |
| lejos | 55 | ±8 | 0.2 % | | Paris and Miami |
| movil | 30 | ±30 | 1 %, in twos | 0.15 s every 8 s | a phone on 4G |
| cuba | 75 | ±50 | 2 %, in threes | 0.3 s every 6 s, 3.5 Mbit/s up | a phone in Cuba |
| mala | 120 | ±100 | 5 %, in fours | 0.5 s every 5 s | a phone at the edge of its signal |

The delays and speeds are measured ones: Cuba's from speedgeo.net (October 2025 to September 2026), Paris to Miami from hatsnet.io, 4G's from Rohde & Schwarz (2020). **How uneven a phone's line is and how much it loses are our own guess**, on the hard side: no source gives them.

## Not answered

- A real phone on a real street, and a real house in Cuba. The relay imitates them.
- Whether a fight at 200 ms feels fair to a person. The rule is fair (nobody is bitten where they saw they were not), which is not the same.
- Steam's network (v2). It replaces the part below the game, and these moments can be played over it with the same tool.

## How to run it again

`python3 -I tools/net/bad_line.py --godot godot --lines casa,movil,cuba --party 2` plays the moments and writes a table a line; `--party 4 --lines casa+movil+cuba` gives each friend a line of their own; a line can also be numbers, `75/50/2` (delay one way in ms / unevenness in ms / loss in %).

## Sources

- [speedgeo.net, Cuba](https://www.speedgeo.net/statistics/cuba): mobile 4.3 Mbit/s down, 3.5 up, ping 148 ms; broadband 8.6 and 4.5, 107 ms
- [Internet Society Pulse, Cuba](https://pulse.internetsociety.org/en/reports/CU): 4.0 Mbit/s on mobile, 3.8 on broadband
- [hatsnet.io, Paris to Miami](https://hatsnet.io/docs/network/latency/pairs/par-mia-rtt.md): 107.5 ms there and back
- [Rohde & Schwarz on 4G and 5G latency](https://www.rohde-schwarz.com/us/_253380.html): 25 to 40 ms at the median on good 4G, over 100 when the phone changes antenna
- [Klei's guide for Don't Starve Together](https://support.klei.com/hc/en-us/articles/360029555272-Network-and-Performance-Troubleshooting-Guide): it advises servers with a ping of 150 or below
- [Lag in fast online games, arXiv 2301.07788](https://ar5iv.labs.arxiv.org/html/2301.07788)
- [Godot's copy of ENet, 4.7.2](https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/thirdparty/enet/protocol.c): the wait that doubles
