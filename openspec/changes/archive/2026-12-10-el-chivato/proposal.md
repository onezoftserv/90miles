# Proposal: el-chivato

## Why

The patrol is the only thing on an island that watches the party, and it watches from the sea. The system the balseros leave is made of neighbours who watch too. El chivato puts one of them on a cay: a small man with a small power, who can be paid, dodged or ignored at a price. It gives the things trade made valuable a second use and gives stealth a reason on land.

## What changes

- **Eusebio**, a handwritten NPC (es + en) on island 5, with an informer file (`npc_informer_eusebio.tres`).
- **He notices** a living player he can see within his reach (6 tiles by day, 3 from dusk to dawn). A hidden or submerged player, or one who stays out of reach, is never noticed. An unnoticed party owes nothing: that is the third option.
- **Grace.** Once he has noticed the party he gives it 90 s. He calls two warnings as it runs out (shown over him on every peer).
- **The daily tribute.** A player who has talked to him and holds out an item of value pays with the hold: enough units of that item to cover a tribute worth 3. Paid, he is quiet for the rest of that day. A new day, a new tribute.
- **Unpaid, he informs.** Every patrol boat of the island that is away comes to its horizon at once; an island whose patrol roll put no boat there gets the boats its own patrol rule names. From then on he signals every 20 s with a noise at his feet, which a boat in sight hears by the patrol's existing noise rule and answers by landing its squad. A late tribute stops the signalling.
- Nothing new in the patrol: he uses its loop clock, its noise trigger and its spawn rule.

## Solo

One offline player has all three options: pay with what they carry, stay hidden or out of his reach, or let him inform and deal with the squad. No rule needs a teammate. In co-op the tribute is the party's: one payment by anyone covers everyone for the day.

## Calls made without the owner

1. He cannot be harmed, tied up or bribed for good. He is daily life, not a boss.
2. He informs on the party, not on a player: there is one grace clock.
3. Official voice: he speaks in the formal Spanish of notices and committees, because that is the joke. He quotes no real person and names no real organisation's leaders.
4. Island 5 only, always there, for now. The data rule is the edit to move him.
