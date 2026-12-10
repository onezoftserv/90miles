# Design: rest-and-sleep

## Shape

- `RestTuning` (`game/scripts/components/rest_tuning.gd`, `game/resources/rest_tuning.tres`): every number and colour. Loaded when asked for (`RestTuning.standard()`), never preloaded as an export default.
- `RestKeeper` (`game/scripts/world/rest_keeper.gd`), a plain `Node` the island adds to the session in `SandbarIsland.furnish` under the name `Rest`, like `PalmSync`: the same path on every peer, gone with the island's furniture on travel, absent at sea. Not an autoload.
  - Host: `rest_for(peer)`, `wake_for(peer, why)`, `step(delta)` (from `_physics_process`). State is three dictionaries by peer: who rests and how (`SIESTA`, `SLEEP`), seconds slept this night, health a step ago.
  - Intents: `request_rest` and `request_wake`, `@rpc("any_peer", "call_local")`, acted on only by the host for the sender's own player.
  - To every peer: `receive_rest(peers, states, asleep, needed)` when it changes (and to a joiner on `CoopSession.join_state_sent`), `receive_note(note)` to one peer. A client checks the sender is the host, the lists pair up and each state is a real one.
  - Each peer: sets `PlayerBody.rest_state` from the host's list, draws the "z z" mark, drives its own `ScreenFade` (found among its ancestors' children: the shell's) and its `RestOverlay`.
- `RestOverlay` (`game/scenes/ui/rest_overlay.gd`): a `CanvasLayer` on the fade's layer, later in the tree, so its three lines read over the covered screen and under the run menu. With the eyes open it shows the hint or one short line under the objective row.
- `PlayerBody.rest_state` (one field) and `pinned or rest_state != 0` in `advance`: a resting body lies still on the host and in its owner's prediction. No new synchronizer property: the keeper's reliable message carries it.
- `SurvivalMeters.rest(delta, energy_per_s, thirst_per_s)`: the siesta's step. `sleep_night()` is unchanged and now has its caller (`RestKeeper._dawn`).
- Input action `rest` in `project.godot`; one row on the Controles card; 18 lines in `hud_text.tres` (`lines`, keys `rest_*`).

## Decisions

1. **Faster time is the engine's time scale, behind one callable (`RestKeeper.rate_sink`).** The brief's rule is that skipping time must go through the same clock and never teleport state. The clock runs in `WeatherManager._process`; the raid's delay, warning and length, the patrol's lap clock, the fires' burn, the rain catchers, crafting and the meters each count their own frame time. Speeding the clock alone would end the night before the raid's rolled delay and silently cancel raids (sleep would be a free skip, not a gamble); speeding each consumer by hand means an edit in every one and a new one forgotten later. With the time scale, physics still steps at 1/60 s, only more often per frame (6, under the engine's cap of 8 a frame), so every system takes exactly the steps it would have taken awake. The scale is 1 unless every living player on the island is asleep, which also means no player acts under it. It is restored when anyone wakes and when the keeper leaves the tree. Tests swap the callable for a recorder; one test checks the real switch against `WeatherManager`'s own clock.
2. **Clients keep their own pace.** A client's engine is not scaled. It takes the host's synced state as always; the host's periodic sky message is on scaled time, so it comes six times as often, and the host sends the sky once more when the rate drops so a client's clock is right the moment eyes open. A sleeping client sees nothing meanwhile.
3. **Waking by threat reads what already exists.** `RestKeeper.island_threat`: the island's `RaidDirector` in `WARNING` or `RAID`, or any patrol boat whose `PatrolRoute.squad_ashore()` is true (rowing in, ashore, rowing out). A boat merely alerted offshore does not wake anyone: the gamble is that the smoke of your fire may bring it. Thieves never wake a sleeper unless they hurt them.
4. **A hit is a step's loss of more than `hit_epsilon`.** Thirst's and bleeding's drains are well under it per step even at the faster rate's fixed step, so they do not count; an empty thirst has its own waking, before it costs health asleep.
5. **Blindness is the existing fade, held.** `fade_out` is asked again every frame while resting, which is the API's stated way to hold past its safety time; the fade covers the HUD, so there are no prompts. The keeper clears only a fade it holds. `GameShell` already releases a held fade when the run ends.
6. **Any press wakes; the host also reads the intent.** The local keeper sends `request_wake` on any key, button or mouse press (not the fullscreen toggle); the host also wakes a resting body whose intent moves, runs or interacts, so a stick push counts and a client cannot stay "asleep" while walking.
7. **Who must sleep.** Living bodies on the island: not dead, not left by a route, not taken. Downed, captive and disconnected (downed) players are in the count and cannot sleep, so the rate stays 1 for them.
8. **Siesta needs shade, not a hut.** `TerrainQuery.is_shaded` is what the heat rule already reads, so a palm on a reef works. The study's "toldo" is the raft's, at sea, where there is no keeper.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Siesta Lean-to*: a shelter that is slept in by day, trading hunger for sanity and cooling. Borrowed: a daytime rest tied to shade and to the hot hours, with a meter paid for the one restored. Changed: ours pays thirst for energy (energy is the meter with one source), needs no built structure, and blinds the player, which is our own twist.
  - *Tent*, *Straw Roll*, *Sleep*: sleeping is only allowed at night with no danger near, restores meters while another drains, and in multiplayer the night passes faster only when everyone sleeps. Borrowed: the "everyone asleep" rule for faster time, the refusal while a threat is near, being woken by harm. Rejected: a bed item or structure with uses (a fire or a roof is the bed), healing from sleep, a per-second restore (ours is one award at dawn through `sleep_night`), and any of its numbers.
  - *Hound/DST*: an attack announced ahead by sound. Already our raid warning (`island-threats`); here the warning is what wakes the party.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's documents record nothing about resting or sleeping in these three, and their sources were not read for this change, so nothing is borrowed or rejected from them here. The general shape of a roguelike rest command (one command, interrupted by the game when a threat appears) is the genre's common knowledge and matches what we do; checking the three sources for it is task 6.2.

## Risks

- **The time scale is global.** Anything on the host that should not run faster does while the party sleeps: the join timeout and the disconnect grace of `CoopSession` count scaled seconds (a peer mid-join during a slept night has 10 scaled seconds; a dropped player is downed, which already holds the rate at 1). The host's own fade and overlay animate faster. If a later feature needs real seconds on the host, it must read the wall clock.
- **Solo pause while asleep** leaves the scale at 6 under a paused tree; the press that opens the menu wakes the player first, so in practice it is 1.
- **Balance.** +50 energy at dawn and +36 from a whole siesta are large against a meal's +10. The run bot does not rest, so its seed-1 win does not move; the numbers need a played night.
- **Canvas order.** The overlay relies on a later `CanvasLayer` of the same layer drawing above the fade. Checked by reading, not on a screen (headless).
