# Design: yunior

## Reference study

- **Brogue CE**, `becomeAllyWith` and `freeCaptive` (Movement.c): a shackled captive asks to be freed, and freeing it makes it an ally whose `leader` is the player. Borrowed: the companion asks for one thing, and doing it is what makes him join (here: food, which is what he lacks), and he has one leader. Rejected: Brogue's captive is freed by walking into it; ours must be fed, so a party that cannot cook cannot take him.
- **Shattered Pixel Dungeon**, `DirectableAlly.followHero` and `defendPos` (actors/mobs/npcs/DirectableAlly.java): an ally follows the hero unless told to hold a cell. Borrowed: following one person by default. Rejected: orders; a twelve-year-old does not hold a position. `Terror` (actors/buffs/Terror.java): a frightened mob runs from its source. Rejected for him: a fleeing companion on a reef walks into the water where the shark is; his fear is a shout and a blow to everyone's Ánimo instead.
- **DCSS**, `set_nearest_monster_foe` (mon-behv.cc): allies pick the nearest foe. Rejected: he never fights. `_monster_eat_item` (mon-act.cc): monsters that eat what lies around. Rejected, as in `la-jama`: he eats only what a player hands him.
- **Don't Starve Together** (wiki "Pig", "Follower", "Critters", "Sanity"): a pig handed meat follows the player who fed it; critters are adopted, follow their owner and need feeding; nearby monsters drain sanity. Borrowed: feeding as the way to win a follower, following the one who fed him, and a fright felt by the whole party. Rejected: loyalty that runs out (Yunior never leaves his people; he can only be left), and anything of DST's numbers, names or art.

## Decisions

### D1. His own roll, outside the lot
Yunior is the secret ending's key and is no rescued balsero of the lot (CHARACTERS lists him with the important NPCs). Decided: new `NpcSpawnRuleData.own_roll`. A companion whose first ON_GENERATE rule has it takes no part in the lot and does not count toward its three (`CompanionLot.lot_rule`, `counts`). It rolls its rule's chance with the lot's draws (sha256 of the run seed, the NPC id and "own") and stands on one island of the rule's range (`CompanionLot.island_of`), or nowhere. Rejected: Yunior in the lot. He would crowd out a balsero in a third of his runs, and the lot's "nearest stands anyway" would make the secret ending a sure thing in runs where nobody else rolls. Yunior: islands 2 to 5, chance 0.4, scrub or dune ("alone, hiding").

### D2. He joins only when fed
`CompanionKeeper.talk` for a companion with `follow_mode` FIRST_FEEDER: food in the talker's hand that he would eat (the `la-jama` rules: not raw or poisonous, not rotten, not an unknown plant) is taken on the host, one from the held slot, and he joins with his hunger raised by its gain (`_join` takes the gain and the feeder). Food he will not eat: his greeting on a first talk, then `food_refused`, and he stays. Nothing to eat in hand: the greeting, then `ask_food` ("Si me das comida me voy contigo"), and he stays. The standing figure's prompt (`CompanionKeeper.prompt`, the NpcRole hook) reads "Darle de comer a Yunior" while the player holds food, as the joined companions' feed prompt. The greeting plays once per player, as for every standing NPC.

### D3. He follows his first feeder
`CompanionKeeper.Member.feeder`: the player who fed him first (their body, which a reclaim after a drop keeps, so a peer id that changes does not lose him). `_walk` takes that player as the leader while their body is alive, ashore and not gone; otherwise the nearest player, as for everyone else. A meal from another player while the feeder is dead or off the island makes that player his feeder. The feeder is the host's alone and is never sent: every peer sees where he walks.

### D4. His needs
Half rations (`consumption_mult` 0.5: 4,000 s from full), found starving (`start_hunger` 15: the badge says "Tiene hambre" until he eats), 60 health, a small flask (`flask_max` 40) that takes what the others' takes, thirst ×1, the company aura. `seats` 0: he rides any vessel without a seat, the full turtle (two players) included. `max_swim_tiles` 12: a swimmers' route longer than that leaves him (`swims_too_far`; every swim crossing is longer), and he says so as it goes (`refuse_vessel`). Left behind: −20 morale to everyone (`left_behind_morale`; Marisol −15).

### D5. Sharks
New `CompanionData.panic_creature_ids` (reef_shark, el_tigre), `panic_tiles` (6) and `panic_morale` (−10). On the host step, a creature of the list within `panic_tiles` of him, ashore and alive, is noted (by instance) and every living player loses 10 morale (`_weigh`), and he calls out `shark_panic`. Each creature counts once per landing; a new landing starts clean. Ashore only: companions wait aboard at sea (a-bordo).

### D6. Endings
`arrival_ending` 4: *El Niño* picks when he ARRIVED (los-finales; its scene and his lines in it belong to the endings thread). Lost: `ending_chair` in *Los que llegamos*' `empty_chair` (his phone set in the sun to charge) and `ending_last_wall` in *Solo*'s `last_wall` (the goal of two sticks he drew on the cay, his name beside it). Not *Solo*'s `loss` slot: EndingScene.pages fills that one from the scene's own `loss` state, never from a role. Flags `companion_yunior_alive`, `companion_yunior_left_behind`.

### D7. Look
Drawn like the other companions from the tracked people parts: `body_man`, skin row 1, `outfit_tee_shorts`, `hair_2`, and a sky-blue clothing ramp of his own (`#5fcde4`, `#639bff`, `#5b6ee1`, `#222034`). No new art. His size and his own head wait for the heads pass.

### D8. Lines
Spanish first, Havana kid slang (asere, qué volá, candela, tremendo), swears then apologises (soft variants), talks about football and his uncle. No real people: "el diez", never a player's name. Call-out lines (hungry, shark_panic, flask_empty) fit a bubble (120 characters).

### D9. The bot
The run bot never talks to NPCs, so he never joins its runs; his standing figure does not block a cell the bot needs (NpcPlacement's free cells). No band moves.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Roll | 0.4, islands 2 to 5, scrub or dune | `npcs/yunior.tres` |
| Health, hunger at start, share | 60, 15, ×0.5 | `npcs/yunior.tres` |
| Flask | 40 | `npcs/yunior.tres` |
| Longest swim, seats | 12 tiles, 0 | `npcs/yunior.tres` |
| Fear | reef_shark, el_tigre within 6 tiles: −10 morale each, once a landing | `npcs/yunior.tres` |
| Left behind | −20 morale | `npcs/yunior.tres` |
