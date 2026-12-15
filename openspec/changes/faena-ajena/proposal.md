# Proposal: faena-ajena

## Why

In co-op a client never learns that a teammate is in the middle of a timed hold that is not a build: a harvest, a dig, a take-down, climbing a palm, untangling a net. On the client that teammate just stands there until the thing they worked on changes. `work-wobble` left this open (its tasks.md 4.1, TASKS.md "Open from wave 3"): the work tells land a teammate's hold on the host and in solo, but a client has nothing to land it from. Nobody sees a teammate's ring either, on any peer: the hold ring belongs to the local prompt only.

## What Changes

- **A synced "working on" row on each player.** The host writes each player's timed hold as `PlayerNet.net_work`, one short row on the player's existing state sync: the work's prompt id, where the worked thing stands, the seconds held and the seconds the hold takes; an empty row when nothing timed is under way. It rides the 20 Hz `StateSync`, is sent at spawn, and is drawing only.
- **A client keeps it running.** `WorkShown` keeps the newest row on the body and runs the seconds on by the local clock between states, so a ring fills smoothly and the host's next state puts it right. A row that is not valid (wrong shape or type, not finite, a hold over 120 s, held past its length) shows nothing.
- **A teammate's hold ring.** `BodyMarks` draws the prompt's 10×10 hold ring (`HudRing.draw_on`) over every teammate whose timed hold is under way, filled as far as it has gone, on every peer: the host reads the hold itself, a client the synced row. Never over this peer's own player, whose ring is its prompt's. The rope, the closed eye and the open eye win over it, and it counts as a mark, so the prompt and speech bubbles stack above it.
- **A teammate's work lands on a client too.** `WorkFx` adds a teammate's synced hold: the thing worked is this peer's own interactable standing within 4 px of the row's place, the material the row's prompt id. So the wobble, chips and tick of a teammate's harvest or take-down show on every peer.
- `PlayerBody.work_fraction()` gives one answer on every peer: the hold itself where holds run, the synced row on a client.

## What it does not change

- The host still runs every hold; a client never uses, finishes or cancels anything from the row.
- No new RPC and no new world-state key (`CoopSession.WORLD_STATE_TYPES` is untouched: this is per-player state, so it rides the player's sync). `hand_work.gd` is untouched: the net, spear, line and trap holds are ordinary `InteractionHold`s and are sent like the rest.

## Solo

Nothing here needs a teammate. With exactly 1 player, offline, the hold runs as before, the lone player gets no ring over their own head (their ring is the prompt's), and the run is the same with and without the row (`test_faena_ajena_solo.gd`).

## Calls made without the owner (review after playing)

1. **The ring over a teammate yields** to the rope, the closed eye and the open eye: one mark over a head at a time, as today.
2. **The ring shows every timed hold**, labour or not (taking water, a rite, freeing a teammate): it tells you a teammate is busy. Only labour wobbles and chips, as `work-wobble` decided.
3. **No ring over a build**: a build site's interactable is instant and its shared progress already shows in its own prompt and in the wobble.
