# Design: los-lancheros

## Context

The bestiary puts the smugglers in the creature list, but they talk, deal and rob, which is what the standing-NPC framework does: `NpcKeeper` places NPCs from spawn rules, a role (`NpcRole`) owns their talk, prompt, host step and RPCs, `NpcSight` is the informer's rule for who a person sees, and `LancheroTow` already turns a run flag into a shorter next crossing. So the smugglers are a new role, not a creature behavior, and touch neither the creature spawner nor the patrol code.

## Decisions

1. **An NPC role, not a creature.** `SmugglersKeeper extends NpcRole`, added in `NpcKeeper._add_roles`. Their figure is a normal standing NPC; the role hides it (and disables its talk point) while they are not ashore. The creature spawner is untouched.
2. **Ashore by phase.** `SmugglersData.ashore_phases` (night). The host sends `set_ashore` when it changes and to a joiner; clients only show or hide the figure.
3. **Two rolls from the run seed.** `turns_up(run_seed, id)` (30 %) is read by `is_gone`, so on other runs they are never stood. `rolls_deal(run_seed, id, island)` (50 %) falls the first time they see a visible player, or when someone talks to them first. A Músico background or El Chino joined overrides the roll to the deal. The roll is fixed per island, so a reload cannot reroll it.
4. **The robbery has a clock and a reach.** Each player seen is marked for `rob_s` (4 s); at 0, if still within `run_tiles` (8), they lose all but keepsakes and secret things. Sight is 5 tiles, so the player always starts inside the reach and must cover 3 or more tiles. A mark ends early if the player drops, is downed or leaves.
5. **Keepsakes and secret things are never taken**, by the deal or the robbery. They carry story (endings, the secret cay) that a single night should not erase.
6. **The deal is two talks.** The first is the offer (the prompt then reads "Pagar el viaje"); the second pays. Nothing is taken without that second hold, so a player can walk away from the offer. Paying sets the run's tow flag, read by `LancheroTow.applied` with the smugglers' own cut (0.6, much more than the boatman's).
7. **They leave once.** Paid, robbed everyone they saw, everyone got away, or dawn after being seen: `leave` withdraws the figure on every peer with a notice, and the island number is remembered so a restart does not stand them again. Never seen: they stay for the next night.
8. **Nobody is hurt.** A robbery is a loss of things, not a capture or damage: the coast guard's capture stays the one way a run ends at sea.
9. **Their boat is drawn beached beside them (task 7).** `LanchaLook` is a child of the crew's `NpcBody`, made by `SmugglersKeeper._show`, so it hides by day with the figure and is freed with it when they leave, and needs no state or RPC of its own. It lies on the side of the nearer water along their row (east first on a tie, east with none in 6 tiles), its bow toward them and its stern in the surf, read from the island every peer already holds, so every peer draws it on the same side. The sheet (`lancha_lancheros.png`, two 64x24 frames) is hand-drawn in the master palette and rimmed in black like the other boats; the surf at the stern laps in two frames. Rejected: a POI or decor record, which generation would place on every run whether they turn up or not.

## Reference games

- **Shattered Pixel Dungeon, `Thief.java` (`steal()`)** — borrowed: a thief takes a random unequipped item but skips unique ones. Here the robbery takes everything but keepsakes and secret things.
- **Brogue CE, the monkey (`MA_HIT_STEALS_FLEES` in `specialHit()`, `Combat.c`)** — borrowed: theft followed by flight. Here they shove off at once with what they took. Rejected: getting the loot back by chasing and killing the thief; these are people, and the counter is stealth or distance before the theft, not a fight after it.
- **Don't Starve Together, [Krampus](https://dontstarve.wiki.gg/wiki/Krampus)** — borrowed: a visitor who takes your things and then leaves the map with them, so the loss is final.
- **DST, [Pig King](https://dontstarve.wiki.gg/wiki/Pig_King)** — borrowed: a trade made by handing items to an NPC. Rejected: picking what to hand over; the smugglers' price is everything, which is the point of the bestiary's line.
- **Rejected: a sea encounter during the crossing.** A boat at sea with its own chase would overlap the coast guard and the crossing beats; standing on a beach keeps it in the NPC rules and keeps hiding a real answer.

## Risks

- `npc_keeper.gd` is also changed by another open change (the role list). The edit is two lines (a field and an append) and rebases cleanly.
- With El Chino's companion file not yet having joined in most runs, the deal override is mostly the Músico's.
