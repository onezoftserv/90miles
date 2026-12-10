# Proposal: las-consignas

## Why

The found texts are read once and forgotten, and the buried caches are found by walking over them. The painted slogans tie the two together into the game's first small puzzle made of reading: the walls of a cay say what walls say, somebody added a small mark under each, and a folded note says in which order to read them. It rewards walking the whole island and reading the satire, it costs nothing to ignore, and it cannot be failed.

## What changes

- **Ten invented slogans** (es + en, in the formal capitals of official paint), each with a small hand-painted mark under it (a rooster, a conch, a palm, a hook, a fish, a lobster, a flip-flop, a machete, a sun, an eye). Data: `game/resources/consignas.tres`.
- **On island 5** five of them stand on free cells spread over the island (drawn as the painted-slogan sign that exists), picked and placed from the run seed and the island's number. The island generator is not touched.
- **A found note** near the landing names the marks in an order ("primero el gallo, luego la palma…") and says to dig where the last one ends.
- **Reading** a slogan is the sign note that exists. The reader's peer tells the host, which checks the player is there. The reader's libreta keeps each slogan read (once).
- **The order.** The host follows the party's readings: the next slogan of the note's order moves it on, any other starts it over. Out of order nothing happens.
- **The cache.** The order read whole, a buried cache (tool-verbs) shows within three tiles of the last slogan on every peer, and every libreta notes it. It is dug like any buried cache (by hand slowly and for energy, or with the shovel-oar's verb) and holds two chavitos, two tins, a bottle of rum and a flare.

## Solo

One offline player reads the note, walks the order and digs. No rule needs a teammate. In co-op the order is the party's: anybody's reading counts, in the order the host receives them, so two players can split the walk only if they time it; each libreta keeps what its own player read.

## Calls made without the owner

1. Island 5, Eusebio's. The slogans stand where the informer watches, so reading them all means crossing his reach or going round: the two changes make one place.
2. The slogans are invented and attributed to nobody. None is a real slogan or a quote.
3. The order is not hidden from clients (the note says it); only the count of readings is the host's.
4. Reading out of order is silent. No buzzer, no penalty, no counter shown.
5. The cache's contents are fixed, not rolled: a puzzle should pay what it promises.
