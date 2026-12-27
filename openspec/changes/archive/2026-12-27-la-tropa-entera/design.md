# Design

## Decisions
- **A friend's last line is stepped over, not reserved.** Every peer already counts how often each player has spoken from each set, and the host hands those counts to whoever joins. From them each peer can tell which line every friend said last. The next one that is nobody's last is taken and the count goes up by as many, so the counts stay the only thing shared. With every line of a short set in somebody's mouth there is nothing better, and the next one is said. Alone there is no friend to step over, so the lines come one after the other as before.
- **A place given is not a word said.** Whoever joins is given a place in each set to start at. It travels marked as such, or friends would step over a line that nobody heard.
- **In the same second, each screen has its own order.** Two friends who fall due together speak one after the other, and each screen lets its own player go first. The words over one of them may then differ, for that once: the host's counts come with its sky ten seconds later and put them level. The other choice was one order for all, and then the player's own words would wait for somebody else's.
- **Not for what is said so many times a run.** The hint about the solar still is said once for each of its two lines and counted by the same counts, so a step would eat one of them.
- **Whoever died keeps the warning and loses the order.** That the crabs come is what their friends are living through. "Head for the water" is for legs. The king tide is told to them and to whoever is down with nothing to carry up the beach, and a bolt beside their body tells them nothing.
- **For whoever died, where the picture is, there are the clocks.** `CoopSession.view_off_island` asks for the friend they watch, and for the shore they walk while they are a crab. A living player goes by where they are, whomever they look at while they wait. The friend's own words over their head go on as they are.
- **Read means read.** `HudNotice` already says how long a line needs and what share of it makes it read (`READ_SHARE`). A death that had less is said once more when the row is free. Twice at most: a third time would be nagging about a loss. So the row's own queue, which brings back what a returning friend covered, leaves these to their keeper.
- **Words are chosen as they are shown.** The queue of who came back keeps the name beside the line, and picks the sentence again as it goes up.
- **A cross takes the words this game has written longest ago**, by the same memory that turns the other ways of saying things (`way_of`). It was the seed and the number of crosses on this cay, and on the next cay the count starts again. A visit takes the line this player has read longest ago, by the libreta's own memory.
- **A person remembers which line they have said**, next to which topic each player was told. It is saved with the run like the rest. Between ways nobody has heard from them, the old order stands.
- **Only the peer who opened the letter knows it was read.** The run knows that a wreck waits, and each libreta says so in its own way. A run taken up again keeps what the host's player read; a friend who comes back to it has forgotten, and is told as if they had not: true, if a little less.

## Solo
A lone player has no friend to step over or to watch, and a death ends their run. What changes for them is that a companion's death is read whole, that a cross of an old run does not repeat the last one, and that a captive does not speak of leaving.

## Reference games
- Don't Starve Together (wiki: "Announcements", "Quotes"; `docs/REFERENCE_DST.md`): what happened to somebody is announced to all by name, and characters comment on what is in front of them. Borrowed: the news reaches everybody, the comment only whoever stands there.
- DCSS picks a monster's words from a database at random (`mons_speaks`), and shows danger on a channel of its own (`MSGCH_DANGER`). Rejected: chance, which meets itself within an hour. Borrowed: an alert does not give way to advice.
- Brogue CE and Shattered Pixel Dungeon have one player, and no such case.
