## Reference games

- **Shattered Pixel Dungeon** (`Hero.java`, `die`; `Ankh.java`): a blessed ankh brings the hero back where they stand, and the ankh leaves the bag. Rejected: the item leaving. The medal is a memory from home and stays in the bag, so its card has to say it is spent.
- **Brogue CE** (`Items.c`, `itemDetails`): what an item does is told as it stands now, charges left included. Borrowed: the card says what the medal can still do, not what it could.
- **DCSS** (`player.cc`, `_felid_extra_life`; `ouch.cc`): a felid's lost life is a line, and the status screen shows the lives left. Borrowed: what is left can be read afterwards, in our case on the card.
- **Don't Starve Together** (wiki: Life Giving Amulet/DST, Meat Effigy/DST; `docs/REFERENCE_DST.md`): the amulet breaks when it works, so nobody counts on it again. Ours stays, which is why its card must say it.

## Decisions

- **The save is told, not synced.** `free_revives` stays the host's own number. The host already tells the saved player's peer once (`receive_free_revive`); the card reads that, so nothing is added to what every body sends 20 times a second. A player who comes back to a co-op run after leaving reads the general rule on the card again, which is still true as a rule.
- **The words of a spent keepsake are data** (`spent_es/en`), beside its effect.
- **The goal is in the libreta, not in a toast.** A message in the middle of a run that a keepsake was won was decided against in `lo-ganado`; the page is read when the player asks. It is the same goal the title named: both read the profile and pick with its run count, which does not change during a run.
- **What the run has done counts on the page**: crossings, getting up, the coast guard, islands reached and creatures killed. The profile still hears of it only at the end, so a run that is thrown away gives nothing.
- **Solo.** One offline player gets all of it; the only message is for a client.
