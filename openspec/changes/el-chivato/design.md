# Design: el-chivato

## Shape

- `InformerData` (`scripts/npc/informer_data.gd`), loaded by `InformerData.of(id)` from `res://resources/npc_informer_<id>.tres`: `tribute_value`, `notice_tiles_day`, `notice_tiles_night`, `grace_s`, `tell_at`, `signal_every_s`, `signal_noise_tiles`.
- `InformerWatch` (`scripts/npc/informer_watch.gd`), pure: states IDLE, SEEN, INFORMED, PAID; `step(delta, day, noticed, data)` returns the events of that step (noticed, tell, informed, signal, new day). The host owns one per informer.
- `InformerKeeper` (`scripts/npc/informer_keeper.gd`), the NPC keeper's role "Chivato" (see trade's design for roles):
  - host, each physics tick: asks whether any living, visible player (`InformerKeeper._notices`: not hidden, not submerged) is within his reach, steps the watch, and acts on its events;
  - `set_watch(npc_id, state)` to every peer and each joiner words the prompt ("Darle algo a Eusebio" only while a tribute is owed and the hand can pay);
  - his warnings go through the keeper's `call_out` RPC, shown over him.
- **Paying** is the NPC's ordinary hold, which already runs only on the host. `TradeValues` prices the held item; units = ceil(tribute / unit value).
- **Bringing the patrol sooner** uses what exists:
  - `PatrolRoute.set_clock(0)` on each boat that is away puts it on its horizon now;
  - `CreatureSpawner.call_patrol()` (new, public, 10 lines) spawns the island's own patrol entries when the chance roll left it empty, through the same code the roll uses;
  - his signal is `session.events.make_noise(his position, signal_noise_tiles, &"chivato")`, which `PatrolTriggers.noise_heard` already judges (a boat must be in sight, the radius must reach its data's minimum).
- The run flag `chivato_informed` is set when he informs, for endings and later lines to read.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: monsters that shout wake others, and a shopkeeper who turns on a thief. Borrowed as an idea: a creature whose only attack is to call something worse. Rejected: a fight with him.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row for this change):
  - *Antlion* and its tribute: a standing creature whose mood falls with time and is raised by gifts; left unpaid it sends trouble after rising warning signs. Borrowed: the daily tribute in items of worth, the warnings before the consequence, and that the consequence is somebody else arriving. Rejected: a rage meter that carries across days, and its numbers; ours is a per-day grace that starts only when he sees the party.
  - *Hound* waves: warning sounds that grow before an attack. Borrowed: two tells before he informs.

## Decisions (made without the owner, for review)

1. Tribute worth 3: two coconuts, one tool, one chavito. Cheap, but it is something every day and the stay on island 5 is the long one before the last crossings.
2. Grace 90 s, tells with about two thirds and one third of it left.
3. Night halves his reach rather than blinding him.
4. Talking to him counts as being noticed: you cannot ask the price and stay unseen.
5. A late tribute stops the signals but does not send a boat back; its own loop does.
6. No sound cue of his own; the patrol's existing cues play when a boat answers.

## Risks

- The run bot (seed 1, attentive solo) still wins with him on island 5 (checked 2026-12-10: WIN, 6 islands). The bot neither pays nor hides; if a later patrol change makes his squad deadlier, teach the bot to pay.
- A patrol change that renames `set_clock` or the noise trigger breaks `test_el_chivato.gd`'s last test, which is its purpose.
