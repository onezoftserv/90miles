# Design: la-cama

## Context

See proposal.md for why. The pieces this builds on:

- **`RestKeeper`** (`scripts/world/rest_keeper.gd`, the island's rest on every peer) already owns lying down and getting up.
  - It holds two rest states, `SIESTA` and `SLEEP`, as host state. It sends them to every peer as bytes and draws closed eyes and a mark on each peer.
  - It has the waking rules (own press, a hit, a threat).
  - It has the one switch that runs the host's simulation `sleep_rate` (6) times faster while every living player on the island sleeps.
  - A night's sleep is tied to the night phase: `_step_peer` gets up a `SLEEP` that is no longer at night, and `_dawn` gets every `SLEEP` up.
- **`SurvivalMeters.tick`** drains thirst and hunger from the body's `MeterContext`, then harms an empty thirst or hunger. The body builds that context every host step (`player.gd` `_meter_context`) and already reads its own rest state there (`still`).
- **`PoiFittings.furnish`** stands each standing POI's service from its data (well, lookout, hole dive, generator) at the POI's cell, with the same name on every peer.
  - The family's house (`casa_de_la_familia`, `stands`, `shade_tiles` 1) has its anchor in the middle of its 3×3 roofed block.
  - Its data lists `Feature.BED`, but nothing reads it.
  - Rosita never stands on the anchor (NPCs take the nearest free cell, never the anchor itself).
- **The clock:** a day is 720 s on the clock (30 s an hour). The storm key has no patrol boat (the patrol's spawn rules name the sandbar, coast, mangrove, reef and rocky families, not the storm), but an island raid can come.
- **`HurricaneKeeper.of(session).sea_closed()`** is true while the hurricane is warned or blowing.

## Goals / Non-Goals

**Goals:**
- A bed as data on a POI, stood as a fitting on every peer, and a day in it as a fourth rest state on the host, sent and drawn like the others.
- The day costs time, not food or water: a sleeper does not run dry or starve in it. What was already hurting them (a bleed, a sickness) runs its course, and the day's end heals it.
- Solo first: a lone player's day takes 2 real minutes at the existing pace.

**Non-Goals:**
- Staying with the family as an ending. That belongs to the endings work and the owner, so Rosita's invitation is a line only.
- Beds elsewhere: the hull camp's beds belong to the shipwreck reef, which is built in the owner's other chat. They become a data row when that island wants them.
- A body drawn lying in the bed. The rest mark and the closed eyes already say who sleeps, and the cot's net shows it.

## Decisions

**D1. A bed is a `BedData` on the POI, stood by `PoiFittings`.**
- `PoiData.bed: BedData` (a data part, inline in the POI's file like its generator) holds `day_s` (720), `hold_s` (1) and `slept_flag` (`cama_familia_dormida`). The words are HUD keys: the prompt, the storm refusal, the title, the get-up hour and the waking line.
- `PoiFittings.furnish` stands a `Bed` (`scenes/levels/bed.gd`, an `Interactable`) named `Bed_<poi id>` at the POI's cell, after the POI's other fittings, in the same id order.
- For the family's house, the POI's cell is the anchor: the middle of the roofed room, which no NPC takes. Its prompt sits beside Rosita's talk point without overlapping.
- Alternatives:
  - Reading `Feature.BED` was rejected: a flag has no numbers, and the hull camp's "Beds" would get the family's day for free.
  - A bed in the rest tuning was rejected: one bed per island is data about a place, not about resting.

**D2. A day in the bed is a fourth rest state, `BED`, in `RestKeeper`.**
- The bed's completed hold calls the host's `RestKeeper.lie_in_bed(peer, bed)`. It checks, in order:
  - the player can act (the existing `_can_act`);
  - the hurricane is not warned or blowing (a new note, `BED_STORM`);
  - no threat (`THREAT`);
  - thirst is not empty (`THIRST`).
- Then `_states[peer] = BED`, and the state is shared exactly as the other states are (bytes, so no message changes shape).
- `_step_peer`'s `BED` branch:
  - It wakes the sleeper on a hit, on their own intent, or when the island is left, as the night does.
  - It skips the night's checks: the phase, the bed of fire or roof, and empty thirst.
  - It adds the step to `_bed_s[peer]`. When the total reaches `day_s`, it restores the player (D4), sets the slept flag, wakes them with `WOKE_BED` and takes `day_s` off the count.
- `_dawn` leaves `BED` alone. A threat wakes `BED` with the others. `_sleepers()` counts `SLEEP` and `BED`, so the pace rule and "X de N durmiendo" need no other change.
- `_bed_s` lives as long as the keeper, so the seconds add up over the stay. They are not kept when the island is left.
- Alternatives:
  - A separate `BedKeeper` was rejected: it would have to repeat the waking rules and the pace switch, and two keepers could disagree about who sleeps.
  - Setting the clock forward a day was rejected: the rest rules promise that "no phase is skipped", and the island's refills, tide, weather and fires all read the one clock as it runs.

**D3. Cared for: `MeterContext.cared_for`.**
- `player.gd` sets `cared_for` when its rest state is the bed's: `PlayerBody.REST_BED`, an int equal to `RestKeeper.State.BED`, checked by a test.
- The player script does not name `RestKeeper`, as it already compares `rest_state == 0`. The world scripts must not be pulled into the player's load.
- `SurvivalMeters.tick` skips the thirst and hunger drains and the empty-meter harm while `cared_for` holds. Everything else runs as it would: heat in the shade, morale, statuses until the end of the day, and the storm's harm, which cannot reach a roof anyway.
- Why: a day is longer than a low flask lasts. Without care, the bed would wake a sleeper on thirst, or kill one on an empty stomach, after they had chosen to spend the day.
- The doc's "costs a day" is time, not food. DST's tent hunger cost is rejected below for the same reason.

**D4. "Everything" is `SurvivalMeters.restore_all()`.**
- It sets health to `health_max`; thirst and hunger to full; energy to its cap; morale to `morale_ceiling`; heat to 0; sunstroke and visions off; wetness 0.
- It clears every status with its timers (bleeding, burn, the per-status drains), the timed courses (`_timed`: the raw-water sickness is one), the delayed effects and the drain boosts.
- It does not touch `health_max`, the ceiling, luto marks, a promise, the death cause, or anything outside the meters.
- Grief is not slept off, because the game's luto and *La cruz* are about people lost.

**D5. Closed while the hurricane is warned or blowing.**
- From the warning at the landing until the storm has passed, the bed refuses with its own line.
- The storm is the key's boss. A day slept through it at 6× would skip the boss, and the ties, the pit and the shelter it asks for, in two real minutes.
- After the storm the key has no other weather of its kind, so a sleeper is never in the bed when a hurricane comes. The trade wind after the storm (180 s, the sail's best wind) passes while they sleep: that is the day's real cost on this key.

**D6. Any number in the bed.**
- The pace needs every living player asleep, so a party of four that wants the day must be able to lie down together.
- The family gives up their beds, and the cot is where the hold is.
- A player who would rather stay awake keeps the others' day at real time: the night's rule, unchanged.

**D7. The look.**
- `cama_familia.png` is own work in the master palette, two 24×24 frames rimmed by the structure builder: a low wooden cot on four short legs, a blue-and-white striped mattress and a white pillow, its mosquito net gathered and knotted on a string above it.
- The second frame has a sheet over a sleeper's mound and dark hair on the pillow, with the net let down over it in a tent of pale mesh. A peer shows it while any player sleeps in that bed on its copy of the rest states.
- While a player sleeps in a bed, their own body is not drawn (`PlayerLook` hides its sprite and shadow): the bed's sleeper is them, and the rest mark still floats where they lay down. One frame for any number of sleepers.
- It is drawn on the room's floor cell, below the house's front edge. It is client-side drawing and changes nothing.

**D8. Words.**
- The prompt is standard Spanish (a button): "Acostarse en la cama de la familia".
- The refusal and the waking line are a player's voice, so they use the contractions lightly.
- While in the bed, the title reads "Durmiendo en la cama de la familia", with the hour they get up ("Te levantas a las 14:00"). That hour is read from the host's count and the clock: the remaining seconds added to the time of day.
- Rosita's two lines are in her voice. The CDR, the ration book and the lines are satire of daily life, not of a person.

**D9. Run bot.**
- After the storm key's hurricane has passed and before the bot puts to sea, a careful or veteran bot lies in the bed (walking to the house, holding on the bed) when its health is under 60% of its maximum, or its thirst, hunger or energy is under 50.
- It sleeps until the keeper gets it up. The bot steps the island's rest keeper only while one of its bots lies in a bed, so every stay where nobody does steps exactly as before; the keeper's pace goes nowhere, since the bot's clock runs by its own steps.
- A raid that gets it up sends it to the shallows like any raid. A no from the keeper (a raid on) is tried again 30 s later. Fed above the thresholds on waking, it goes back to its errands and the raft.
- The novice and the rusher never do: they do not know the family's offer.
- A party of bots decides each for itself. One left awake keeps the others' day at real time, as it would for people.
- The RUNBOT line gains `cama seed players stood slept restored` (`stood`: a bed was there to use after the storm). With `--events`, each lying down, each getting up and each no from the keeper is logged with its reason.

**D10. Bands.**
- Heading the storm key (`--heading=storm_family`), this tree against the boat's tree, with the same seeds: careful 20, veteran 10, four players 10, novice 10.
- A run where no bot goes to the bed is the same run on both trees. A run parts from the first time a bot tries the bed: a sleep, or a no with a raid on, which costs it a second. So lanes are compared by wins and causes.
- Measured 2026-12-15, before → after:

| Lane | Wins | The bed, after |
| --- | --- | --- |
| Careful, seeds 1–20 | 12 → 13 of 20 | 13 sleeps in 5 runs, a whole day in 4 of them |
| Veteran, seeds 1–10 | 7 → 7 of 10 | 5 sleeps in 4 runs, none whole: raids got it up |
| Four players, seeds 1–10 | 5 → 6 of 10 | 4 sleeps in 1 run, 2 whole days |
| Novice, seeds 1–10 | 0 → 0 of 10 | never; all 10 runs the same |

- Losses by cause over the four lanes: thirst 13 → 12 and crab raids 5 → 4. Drowning (4), hunger (2), the rock (1) and one stall are unchanged.
- What changed:
  - Careful seed 10 had lost to thirst on the storm key. It lay down there five times, slept two whole days, and won.
  - Four players seed 7 had lost to a crab raid on island 6. Its bots lay down four times on the storm key, two of them for a whole day, and the party won.
  - Veteran seed 10 slept once, a raid got it up, and from there its run lost to thirst one island earlier (5, not 6).
- This heading sends every run to the storm key, and the boat's tree already wins it more than the targets allow: careful 60% (target 35–55%) and veteran 70% (at most 65%). The bed adds one careful win and one four-player win (four players 60%, one run over 55%).
- On the shipped journey (the first offer at every fork, the way the bands are kept), against main's lanes from el-reparto with the same seeds:
  - Careful, seeds 1–20: 12 → 12 of 20. The bed stood free after the storm in 3 runs. In one, the bot slept a whole day on the storm key and still drowned on island 6. The other 19 are the same runs as main's.
  - Four players, seeds 1–10: 6 → 6 of 10, the same 10 runs. No bot lay down in it.
- Nothing is tuned: the shipped lanes did not move. The bot's threshold stays, since lowering it would hide what the bed is worth to a player who listens to Rosita. The heading's over-target lanes go to the next rebalance with the earlier ones (el-reparto's veteran and four players).

**D11. References.**
- Brogue CE, `Time.c` `autoRest()`: rest until health is full and the bad statuses (hallucination, confusion, nausea, poison, darkness) have passed, stopping when the player is disturbed or the danger around them changes. Borrowed: one rest that ends with the body whole, and stopped by any disturbance. Rejected: turn-by-turn healing; ours restores at the end, so getting up early gives nothing (D2).
- DCSS, `delay.cc` `BaseRunDelay::handle` (`RestDelay`): resting stops when the player does not feel safe (`i_feel_safe`) or cannot rest there (`can_rest_here`, `regeneration_is_inhibited`). Borrowed: a threat refuses and ends the rest; the night's threat rule already does this, and the bed keeps it.
- Shattered Pixel Dungeon, `Hero.java` `rest(boolean fullRest)`: a full rest sets `resting` and keeps spending time until something happens; regeneration goes on per turn. Borrowed: rest as spending time with the world running. Rejected: no instant restore in SPD, but ours is the doc's "restores everything".
- Don't Starve Together:
  - *Sleeping*: health and sanity come back slowly at a hunger cost, and the world keeps running. Borrowed: the world keeps running (our pace switch skips nothing). Rejected: the hunger cost (D3).
  - *Tent/DST*: only at dusk and night, needs some hunger, dries and warms, wears out after uses. Borrowed: a roof that dries you (wetness cleared) and refusal while in danger. Rejected: the time limit (the family's bed is any hour) and the wear (the day is its cost).
  - *Siesta Lean-to/DST*: the daytime counterpart that cools. We already have the siesta.

**D12. Tests.**
- `test_la_cama.gd` (unit):
  - the data and the house's bed, no other POI naming one, and the content check's reports;
  - `restore_all` on a beaten body, and what it leaves alone;
  - `cared_for` in `tick`;
  - the keeper's `BED` rules with a stub rate sink and threat (as `test_rest_and_sleep_solo.gd` does): the storm refusal, the day adding up, the restore, a hit, the dawn leaving it, the pace, the flag;
  - `PlayerBody.REST_BED == RestKeeper.State.BED`.
- `test_la_cama_solo.gd` (1 player, offline, through the shell):
  - the bed on the house's middle cell under its roof, and none on a key that drew the resort;
  - land on a storm key; the bed refuses while warned and while it blows; Rosita offers it only after the storm passes;
  - hold on the bed, then step the day (720 s of clock) with the rate stub;
  - get up restored, read the line, hear Rosita's invitation.
- `test_la_cama_net.gd`: a client's hold through the host, the count, both in bed at 6×, both restored with their lines, and a joiner's copy.
- Existing tests that count rest states, fittings or Rosita's states are updated, each with a dated comment. Two were: `test_el_bote_amarrado_solo.gd` (her after-storm talks are 7 lines, the offer last) and `test_el_ciclon.gd` (six gated chat states, the invitation the sixth).

## Risks / Trade-offs

- **The bed makes island 6 and the Strait easier.** The party arrives full. → That is the doc's design, and the price is a day and the trade wind. The bands (D10) say by how much: one more win in 20 careful runs and in 10 four-player runs that head for the storm key.
- **Co-op waiting.** A player in the bed while a friend stays up waits in real time, up to 12 minutes. → That is the night's rule already. The count tells them who is awake, and getting up keeps the seconds slept.
- **Long day at 6×.** 120 s of closed eyes for a lone player. → They can get up any time and keep the count. A faster pace for the bed alone was rejected: one switch, already tested in co-op.
- **Statuses added later.** A new status added to the game would be cured by the bed without a word in this change. → `restore_all` clears the status flags whole, so a new status is cleared too. The unit test names each current one, so a reader sees the list.
