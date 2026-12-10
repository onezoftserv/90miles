# Proposal: la-chismosa

## Why

The night has one answer today: a fire. It stays where it was lit, it needs a bench or two driftwood and tinder, and nobody carries it. And the night does not limit sight at all: the tint goes blue and every pick-up on the island is as plain as at noon, so light is worth nothing for foraging. The study's "La chismosa" (engagement review, wave 2) asks for light a player carries or sets down, bought with fuel and paid for by being seen.

## What Changes

- **The night is dark on each player's own screen.** In the night phase everything farther than 2.5 tiles from the local player is covered by darkness (80 %), except inside the pool of a lit fire, lamp, torch, raft lamp or flare. Drawing only; see "Calls" 1 for why there is no host rule.
- **La chismosa** (`chismosa`): the blackout lamp. In hand at night it is lit: a 3.5-tile pool, the raid's crabs keep 3 tiles from it, and it burns one of its 6 units of fuel every 45 s (270 s, most of a 300 s night). Burnt dry it becomes a *chismosa seca*.
- **El mechón** (`torch`): a stick and a rag. Brighter (4.5 tiles), holds crabs at 3.5, but 4 units of 30 s (120 s), three times as fast in a squall, and it shows from farther.
- **El bidón** (`bidon`): a drum with kerosene in the bottom, four uses. "Cargar" fills a dry chismosa; with a driftwood and a rag carried it soaks a torch instead. Both anywhere, with no bench.
- **Set down.** "Poner" on a lamp or torch in hand lays it where the player stands with the fuel it has. It stays lit there and burns its own fuel, and is picked up like any item with what is left. Not in water.
- **El farol** (`raft_farol`): a raft fitting (1 chismosa, 1 rope). A beached raft with it is a 4.5-tile light at night that burns nothing; at sea, rocks and debris do 10 % less.
- **Seen by your own light.** A player standing in a lit lamp's pool in the dark is made out by a patrol boat in sight, without its beam, from the lamp's reach (chismosa 11 tiles, torch 16, farol 12), and by a soldier ashore from three quarters of that from any side. It fills the spot meter like the beam; a player with a lit light in hand is never hidden.
- **Crabs and lamps.** The night raid treats a lamp's radius as it treats a fire's light: no raider steps into it, a raider caught in it leaves, food lying in it is not taken, a player in it is not a target. One data switch (`lights_hold_raiders`) turns that off.
- **Where they come from.** A buried cache may hold a bidón or a dry chismosa. The bench makes a dry chismosa (broken bottle, rag) and a torch (driftwood, rag, dry grass).

## Solo

Everything is a one-player action: one offline player fills, carries, sets down and picks up a lamp, and the lamp does for a lone player what a second pair of hands cannot (a fire that walks). Tested with exactly 1 player, offline (`test_la_chismosa.gd`), plus host and client (`test_lights_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Chismosa: pool, crabs, seen, fuel | 3.5, 3.0, 11 tiles; 6 × 45 s; squall × 1.5 | `light_tuning.tres`, `items/chismosa.tres` |
| Torch: pool, crabs, seen, fuel | 4.5, 3.5, 16 tiles; 4 × 30 s; squall × 3 | same, `items/torch.tres` |
| Farol: pool, seen | 4.5, 12 tiles; no fuel | `light_tuning.tres` `raft_kind` |
| Bidón | 4 uses | `items/bidon.tres` |
| Lit phases, dark phases | night | `light_tuning.tres` |
| Bare-eyes radius, darkness | 2.5 tiles, 0.8 | `light_tuning.tres` |
| Boat and soldier light factors | 1.0, 0.75 | `creatures/patrol_boat.tres` |
| Raid heeds lamps | true | `threat_tuning.tres` |

## Calls made without the owner (review after playing)

1. **Darkness is drawing only.** The host never asks what a player could see: a pick-up in the dark is still taken by a player who walks onto it. A host rule (no pick-up in the dark) would punish the run bot and every player who knows the island; the dark hides, it does not forbid.
2. **In hand means lit.** There is no on/off: put the lamp away (select another slot) and it is out. It burns only at night, so a lamp left selected by day wastes nothing.
3. **A lamp is filled only when dry** (a dry chismosa is its own item, so the fill is plain data: take one, give the other). No topping up.
4. **No ground recipe for the lamp.** A reef has no bench: there the torch is soaked from the bidón by hand, and the lamp is carried over or dug up.
5. **Found in buried caches, not on wrecks or the flotsam line.** Laying them in a POI moves every generated island's hash while ten changes are being built at once; the line for `TASKS.md` is in the report.
6. **The farol is always "on"** and its sea effect is the fenders' stat at 0.9, day or night; a lamp that helps only at night at sea needs the crossing to know the hour.
7. **Icons are own work, rough** (`tools/art/fixes/items/`), built by the item tool's own steps.
