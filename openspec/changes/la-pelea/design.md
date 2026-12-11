# Design: la-pelea

## Shape

- `PeleaTuning` (`scripts/combat/pelea_tuning.gd`, `resources/pelea_tuning.tres`): every number.
- `Pelea` (`scripts/combat/pelea.gd`): pure rules (`weapon_of`, `reach_px`, `period_for`, `can_strike`, `is_unaware`, `damage_for`, `melee_factor`, `target_for`, `wait_left`) and the host's `swing(body, candidates, now_s)`, which keeps each body's next allowed swing time. One `Pelea` per session (`CoopSession.pelea`).
- `CoopSession.attack()` → `request_attack` (`any_peer`, `call_local`) → `attack_for(peer)` on the host. It uses the session's `_acting_body` (alive, standing, not a captive, the client's action limit) and the creatures of the `creatures` group inside the session, then `show_swing` (authority, every peer) draws a `SwingArc` on the swinger.
- `Creature.struck(amount, by)` (host): takes health, bumps the synced `hit_serial`, wakes a sleeper, asks the brain's new `on_struck` (default: `join_chase` then `begin_chase(provoked)`, which brings the pack call; `SwoopSteal` flees), and on 0 health `_die()`: loot and carried items as pick-ups, `RunRecord.count_kill`, `CoopSession.show_kill` → `draw_kill` (a `DeathPuff`), `queue_free` (the spawner removes it on every client).
- `HitFlash` (a child of every creature, like `NetOver`) draws the flash from `hit_serial`.
- `PlayerInput` sends the press (a request, not part of the `MoveIntent`).

## Decisions

1. **The target is chosen on the host, from where the body stands.** The client sends no target and no position: nothing a client says can strike a creature out of reach.
2. **A swing at the air still costs energy and makes a little noise.** Spamming the button is not free.
3. **Unaware is read from what the brain already has** (asleep, tangled, no chase target, no windup), so every existing and future brain gets sneak hits for free.
4. **`on_struck` is one virtual with a sensible default.** Brains that chase pick the fight; brains that only steal or flee override it. A new creature file needs no code.
5. **The flash is a modulate on the creature node**, so it works with sprite frames and drawn shapes alike.

## Reference games

`reference/` was cloned for this change (`./tools/clone_references.sh`). Ideas only; no code, data, number tables or text copied.

- **Don't Starve Together** (script mirror taichunmin/dont-starve-together-game-scripts, read for ideas; wiki pages *Combat*, *Attack Period*):
  - `components/combat.lua` (`min_attack_period`, `attackrange`/`hitrange`, `ShareTarget`, `SuggestTarget`): borrowed: a time between swings, a reach with slack for the body, and "the struck one picks a fight and tells its kind" (we reuse our pack call). Rejected: area hits and per-creature retarget functions.
  - `components/weapon.lua` and `components/finiteuses.lua`: borrowed: the weapon sets damage and reach and loses a use per hit.
  - `components/lootdropper.lua`: borrowed: a kill drops the creature's loot where it died. Rejected: chance tables (our `loot` is a fixed count).
  - Hit flash on a struck creature (`components/colouradder.lua` family): borrowed as a 0.12 s white modulate.
- **Brogue CE** (`src/brogue/Combat.c`, `attack()`): a sneak attack or a hit on a sleeping or paralysed monster always hits and does triple damage, and a dagger quintuple. Borrowed directly as the idea: ×3, ×5 with a short blade.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`, `surprisedBy`; `items/weapon/Weapon.java`, `DLY`, `RCH`): a surprised enemy is hit for sure; weapons differ by delay and reach. Borrowed: period and reach per weapon. Rejected: accuracy rolls (no misses on a creature in reach: real-time aiming is the skill).
- **DCSS** (`crawl-ref/source/attack.cc`, `player_stab`, `player_stab_weapon_bonus`): stabs on sleeping or distracted monsters, best with short blades. Agrees with Brogue; nothing more taken.

## Risks

- The crab raid gets easier now that crabs can be killed. They still bite, steal, call their pack and come in numbers, and the fight is loud.
- A shark is killable with patience. Sixty health is five spear hits face to face, so a lone swimmer loses that trade. A sneak spear from the raft is the intended play.
