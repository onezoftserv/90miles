# Proposal: meter-voices

## Why

A meter running low is the game's most common danger and today it is only a bar changing colour in a corner. The study of Don't Starve Together (`docs/REFERENCE_DST.md`, engagement review "Spoken meter lines") found that its characters say a line when a need bites, which turns a number into a moment and carries a hint without a tutorial. 90 Millas already has speech bubbles over players (quick chat) and a Cuban voice; this change joins them. The planned *señora que regaña* (a neighbour who scolds you into looking after yourself) is merged in as a tone: some of the lines are what she would say.

## What Changes

- **A line when a meter falls below 50 and below 25.** For thirst, hunger, energy, Ánimo and Salud the step is the meter's value; for Calor, which rises, it is 100 less the value (so Calor at 50 and at 75). The player's character says one short handwritten line in the quick-chat speech bubble over their head, for 4 s, wrapped to 112 px.
- **36 handwritten lines**, three per meter and step, Spanish first with the spoken contractions and an English translation that keeps the slang, in `game/resources/dialogue/meter_voices.tres` (a `DialogueData` of the new kind `METER_VOICES`, one state per meter and step: `thirst_50`, `heat_25`…). A third of them are hints in the voice of the old lady next door: shade and a hat for Calor, a coco, rain or the well for thirst and never the sea, food and a rest for energy, a fire or company for Ánimo, sábila for Salud.
- **Picked in turn from the run seed.** The nth time a player says a step they get variant (run seed + their look slot + n) modulo the count, so every peer picks the same one and the same line is never said twice running.
- **Never spam.** A step is said once and not again until the meter climbs 8 above it (wobbling says nothing); 20 s between any two lines of a player; 90 s before the same step is said again; a step that falls due meanwhile waits and is said afterwards only if it still holds. Falling through both steps at once says the lower one only. A player who is down, in a last stand, hidden, already speaking or under a full screen says nothing until they can. A player first seen with a meter already low (a join, a rebind) says nothing for it. All five numbers are `game/resources/meter_voice_tuning.tres`.
- **Co-op: teammates see it.** Every peer runs the same watcher over every player it sees, from the meters the host already replicates (`player.tscn`'s synchronizer), so the line shows over the speaker on every screen with no new message. No RPC, no new replicated property, nothing a client can forge.

## Solo

Identical: one offline player's own meters are watched on their own machine and the line shows over their own head. `test_meter_voice.gd` runs with exactly 1 player, offline.

## Not in this change

- No voice audio: the bubble's voice clip stays empty (the quick-chat phrases have none recorded either). The line is seen, not heard.
- The señora as an NPC who walks up to you (the study's "La señora que regaña") is not built; only her tone is used.
- The setting for soft profanity is not read, because none of these lines swears.

## Calls made without the owner (review after playing)

1. Calor is spoken about at 50 and 75 (wellness 50 and 25), not at sunstroke (100), so the hint comes while shade still helps.
2. Each peer works the lines out locally from replicated meters instead of the host sending them. Two peers can differ by a frame, and a peer that joins late starts each player's turn count at 0, so it may show a different variant than the others for the same moment.
3. Energy is included although a sprint empties it quickly; the 90 s repeat time is what keeps it from nagging.
