# Design

## Reference games

- The three roguelikes are played alone and have no join to compare with. Brogue CE does compare versions before it plays a recording back (`Recordings.c`), since a recording made by another version drifts: the same reason two copies here must match before they share a run. Borrowed: refuse at the door and name both versions.
- Don't Starve Together (our notes, `docs/REFERENCE_DST.md`, hosting): it hosts from inside the game and falls back to NAT traversal and a relay. Rejected for now: the connection stays direct, with no outside service, so the messages have to carry the player instead.

## Decisions

**D1. Versions meet in the engine's authentication step.** `SceneMultiplayer` holds a peer back until both sides call `complete_auth`; nothing of the session is sent before it. A version inside `request_join` would not do: when two builds' messages differ, that call may be the one that breaks. Each side sends `{version, stamp}`; the client reads the host's and leaves with a reason, and the host only waits for it to go.

**D2. What the stamp covers.** The names, argument counts and rules of every network message and the name of every content entry. Not file bytes: a copy run from the editor and an exported one of the same version would then refuse each other. The cost: two copies that differ only in numbers or in how an island is drawn, with the same `config/version`, are let in. Raising `config/version` with each release covers that.

**D3. A copy from before this change** never says its version. As a host it answers the socket and stays silent, so the timeout says the copies differ. As a client of a new host it is closed after 10 s with its own old wording: nothing here can change that copy.

**D4. Ten seconds.** ENet took 31.5 s to give up. A host on the same network answers in milliseconds; 10 s leaves room for a host frozen while it builds an island. It counts from the request until the versions agree.

**D5. Lost before getting in is a failed join.** Until the lobby or the run shows, a lost host returns to the join screen; after that the "Se perdió la conexión" window stays as it was.

**D6. Which address first.** Adapters whose name says virtual machine, container or VPN go last; then 192.168.x, 10.x, 172.16 to 172.31, the rest. A guess, so up to two more are shown below it.

**D7. A taken port is not swapped for another one.** Opening 7778 in silence would break a router already set up for 7777.
