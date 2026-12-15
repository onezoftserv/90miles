# Proposal: crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada)

## Why

The crossing deals rocks, debris, flotsam, swells, sharks, the cutter, the bottle and the false lights, but nothing that asks the riders a question about other people at sea. The roadmap's `crossing-encounters` lists a raft in trouble, a turtle in a net and a pod passing. The game is about balseros: meeting one whose raft went down is the encounter the crossing is missing; a turtle caught in a drifting net is the same question asked smaller.

## What changes

- A castaway (`naufrago`) clinging to what is left of their raft can drift down a lane, rarely, on any raft crossing after the sandbar's.
- A hold from the deck (or a swimmer's touch) pulls them aboard: every rider's Ánimo rises and the rider who pulled them gets a thing from the castaway's wreck.
- Left to drift past the vessel, every rider's Ánimo falls.
- A line on the crossing HUD says what happened. The castaway is drawn as their own sprite.
- A sea turtle tangled in a drifting net can come the same way: freed, every rider's Ánimo rises and the rider who freed her keeps the tangled net (to undo into a cast net); left behind, every rider's Ánimo falls a little.
- A dolphin pod passing (`el-cardumen`): reached, every rider's Ánimo rises; missed, they swim on at no cost and give nothing.
- All are data: `EncounterTuning` resources (`game/resources/encounter_<id>.tres`), listed in the crossing tuning's `encounters`. A new encounter is a new `.tres`, a flotsam id and a sprite.

## Out of scope

- The castaway joining the party or staying on the next island (a companion is the companions thread's).
