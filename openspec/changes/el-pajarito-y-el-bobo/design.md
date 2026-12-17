# Design: el-pajarito-y-el-bobo (the crossing's two harmless birds)

## Decisions

- **Data only for the birds.** Both are `ambient` creature files with a CROSSING rule, `follows_vessel`, the AIR domain and one sighting effect (+5 Ánimo, `ONCE_PER_DAY`), the numbers of the BESTIARY and of the test fixtures (`pajarito_prueba`, `pajaro_bobo_prueba`) the ambient tests already run. The crossing roll places them on one of the deck's four corners, where they stay until they leave or the crossing ends.
- **Nothing off the coast.** The BESTIARY gives the booby "crossings", but `la-fauna-del-cruce` keeps the first two crossings the raft lesson, and the solo shell test checks that no crossing creature rides off the sandbar. So the booby's rule lists MID, FAR and FINAL, and the songbird's MID and FAR at DAWN.
- **The noise flight in `ambient.gd`.** A NOISE counter that answers FLEE or REMOVE makes the brain listen to `CreatureWorld.events.noise_made` the first tick, as `patrol_circle_strike.gd` does for the bull shark; a noise whose radius reaches the creature sets `heard`, and the next tick starts LEAVE through the same path a squall takes. It disconnects when the creature leaves the tree. A creature with no such counter never connects, so the booby, the pelican and every fixture behave as before. `min_noise_radius_tiles` 0 means any noise that reaches it.
- **The reward is paid on arrival.** The sighting is paid when the bird settles (ARRIVE to STAY), as for every ambient creature, so a noise after that costs the company, not the Ánimo already given. A noise while it is still flying in sends it off before it settles, and then nothing is paid.
- **Solo.** Nothing needs a second player: one rider sees both birds, keeps quiet or not, and weathers the squall alone.
- **Art.** Six cells each, drawn by hand as fills in master palette colours and rimmed black by `creatures.py`: two perched (`idle`) and four flying (`move`), with `arrive` and `leave` drawn in the air. The songbird is 16x16 (an olive back, a yellow breast, a white brow); the booby is 24x16 (a chocolate-brown head and back, a white belly, a long pale bill and yellow feet).

## Reference games

- Brogue CE: `aggravateMonsters` (`src/brogue/Items.c`) reaches every creature whose path distance to the noise is within its distance. Borrowed: a noise has a reach, and a creature inside it hears it. Rejected: it alerts the creatures it reaches toward the noise; the songbird goes the other way.
- Shattered Pixel Dungeon: `Mob.beckon` (`actors/mobs/Mob.java`) turns a wandering mob toward a cell it heard. Rejected for the same reason. `npcs/Sheep.java` is a creature that cannot be hurt, does nothing and vanishes after a set span; borrowed: the bird's stay ends on its own and nothing can harm or fight it.
- DCSS: `butterfly.yaml` (`dat/mons/`) is a flying monster flagged `no_threat` and `no_exp_gain`, with no attacks. Borrowed: a living thing in the scene that is no threat and earns nothing by being fought; the birds have no health and take no blows.
- Don't Starve Together (wiki page "Birds", our notes in `docs/REFERENCE_DST.md`): birds fly in, stay a moment and leave, and flee when a player comes close; the ocean bird never lands on boats or steals fish. Borrowed: a bird that comes and goes on its own and is scared off. Rejected: fleeing at a player's approach (a raft has no room to keep away; the songbird minds noise, not distance) and the bird that never lands on a boat (ours do).
- No code, data tables or text copied from any of them.
