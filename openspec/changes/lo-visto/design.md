## Reference games

- **Shattered Pixel Dungeon** (`windows/WndJournal.java`, `CatalogTab`; `journal/Catalog.java` and `journal/Bestiary.java`, `totalSeen`, `totalItems`, `totalEntities`; `Messages` keys `not_seen_*`): one page for all that can be met, headings with seen of total, and a line for what was not met that still says something. Borrowed: seen of total on each heading, and every unseen row can be read. Rejected: its picture grid. A cay has no icon of its own, and a name or a mile says more than a grey square.
- **Don't Starve Together** (wiki, "Scrapbook"; `docs/REFERENCE_DST.md`): a page across runs of what the player has come across, the rest on show without its colours. Borrowed: the page is the player's, not the run's. Rejected: learning in stages by examining, which asks for work on a page meant to make you want to leave it.
- **DCSS** (`dgn-overview.cc`, `_get_unseen_branches`): the overview lists the branches not found yet with the range of depths where their entrance may be. Borrowed: this is the idea the page rests on. An unseen cay says at which mile it may stand, so the player knows where to look and not what is there.
- **Brogue CE** (`IO.c`, `printDiscoveries`): unidentified kinds are listed with how often they turn up. Rejected: chances as numbers. "Hay veces que encuentras otra cosa" is enough, and the odds are the generator's to change.

## Decisions

- **A third side of Recuerdos, not a new window.** The page already turns between keepsakes and endings, and it is where the title and the summary lead.
- **Each variant is a cay of its own.** The dark lighthouse and the lit one are two different evenings; counting both as "the lighthouse" is how the variants stayed a secret.
- **Read from the journey, the chains, the islands and the routes.** A new cay or a new way off is on the page with no script change.
- **One name is one way off.** Two route files that share a name (La Esperanza II, mended alone or with Ramón) are one row.
- **An unseen row never gives its name.** It says the mile, or the cay it belongs to when the player knows it. "¿?" with no hint would be a wall; the name would spend the surprise.
- **The patrol's dinghy has its own words** (`untried_hint` in its data): no cay offers it, the guard brings it, so nothing can be worked out from the tables.
- **The secret cay is on no list and in no total.** `off_graph` keeps it out in one place (`LoVisto.key_of`).
- **An old profile loses nothing.** What was counted by family and not by variant reads as the standard cay, which is what most of those runs met. It can be wrong for a variant seen before this change; the first run back on it puts that right.
- **The raft is nobody's discovery.** It counts on the page and is not a prize.
- **"Otra manera de salir" waits for island 3.** A player still learning the first raft has a nearer goal (`una-meta-a-tu-alcance`).
- **A guest forgets the island it built while waiting**, as `tu-parte-del-viaje` already does for the family: what that one counted is taken back when the host's arrives, and stands when the host's is the same.
- **Solo**: the whole page is one player's own, offline. In co-op each peer reads its own profile, and nothing is sent.
