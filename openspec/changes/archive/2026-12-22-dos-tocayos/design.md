## Context

`CoopSession.default_name` already numbers a player who sends no name, but the first-launch window saves "Balsero" when the field is left as offered, so a client never sends an empty one.

## Reference games

- Shattered Pixel Dungeon, Brogue CE and DCSS: one player a game, so nothing to borrow for two of one name. DCSS (`crawl-ref/source/monster.cc`, `monster::name`) tells its monsters of one kind apart by article and position, not by number. Rejected: a teammate is called by name across a beach.
- Don't Starve Together (wiki page "Multiplayer"): names come from the platform account and each player has a colour. Borrowed long ago: the colour beside each name. It is not enough alone, since a bubble and a prompt carry no colour.

## Decisions

- **D1. The host numbers, once, on joining.** The roster is the one place every peer reads names from, so rows, bubbles, prompts and the summary all follow. Rejected: numbering in each label, which two peers could order differently.
- **D2. Any name, not only "Balsero".** Two Papos are as hard to tell apart.
- **D3. The number fits inside the 16 characters** by cutting the name's end, so no row grows.
- **D4. A player who comes back keeps their row.** Reclaiming moves the old entry to the new connection and never goes through the numbering.
- **D5. The trade button is what a friend has to do while they wait,** so it is what is selected. The lobby that is still opening keeps "Salir": cancelling is all there is to do there.
