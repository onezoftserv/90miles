# Proposal: creature-tells

## Why

The DST study (`docs/REFERENCE_DST.md` "Leashing and aggro", "Kiting", "Birds landing and scattering"; engagement review rows "Se cansan y se van", "Creature windups", "La desbandada") found three places where our creatures act without showing it. A chase never ends in a way the player can read. The night raid's bite has a windup the host already times and nobody draws. And nothing in the world reacts to a threat before it reaches the player, so a patrol, a shark or the crabs arrive unannounced unless the player was already looking at them. All three are small, and none needs combat.

## What Changes

- **Se cansan y se van (leash, give-up, pack call), as creature data.** `CreatureData` gets `leash_tiles`, `give_up_s`, `give_up_rest_s`, `give_up_sound_id`, `give_up_sound_db`, `pack_call_tiles` and `pack_call_max`. A chasing creature gives up when it has been drawn its leash from where the chase began, or when its player stands where it cannot go (water for a land creature; the shore margin or the sand for the shark). It then stands still for `give_up_s` showing the give-up tell (three dots over it, its sprite paled, its give-up sound), walks home and rests `give_up_rest_s`.
  - *Raid crab*: once it has its player within sight the march is a chase (leash 12 tiles). Given up, it goes back to the nest, rests 6 s and comes out again while the raid lasts. A raider that starts a chase calls up to 3 raiders within 4 tiles to the same player.
  - *Land crab*: a pinch that lands is a fight picked. That crab and up to 2 land crabs within 5 tiles chase the pinched player (leash 6 tiles), give up at the water, a fire's light or the leash, and walk back to where they started. The 3-pinch cap of `tuning-pass-1` still holds per crab.
  - *Reef shark*: a swimmer who reaches the shore margin or the sand, or draws it 14 tiles, is given up with the tell (1.5 s) before it patrols again. It gave up silently before.
  - Players cannot hit creatures, so there is no flee-when-hurt line; it waits for combat.
- **Drawn windups.** `Creature.windup` (0 to 1, synced with the creature) is written by the host's brain while a hit winds up: through the last `windup_s` of a crab's attack cooldown (0.6 s of 1 s), the last `windup_s` (1 s) of a shark's circle that will end in a strike, and the last second before a crossing's shark pass. Every peer draws it (`CreatureTell`): a land creature raises two claws that go from yellow to red and blink before the bite; a water creature's fin rises and dips as it lunges. No hit's timing changed.
- **La desbandada.** Ambient wildlife, drawing only (`WildlifeView`, `WildlifeCritter`, `resources/wildlife_tuning.tres`): shore gulls (by day) and small sand crabs (always) stand on free beach and dune cells of every island, and three gulls fly beside the vessel on a crossing. `CreatureData.scare_radius_tiles` says how far a creature scares them (patrol boat 12, shore soldier 9, raid crab 7, reef shark 6; a boat's dinghy uses the boat's while its squad is out, a crossing's warned fin the shark's). An animal inside a threat's radius waits a moment and gets away in the direction pointing from the threat (gulls lift and fade, crabs run and dig in), stays gone while the threat is near its spot, and comes back 10 to 12 s after. So the animals between a threat and the player go off before the threat gets there, and which way they go says where it comes from. A player walking up only makes an animal sidestep, so the scatter stays a warning. They are built from the seagull's and the land crab's frames (the crab at half size and sand-tinted). Nothing about them is simulated or synced: each peer reads the synced creatures and draws for itself.

## Solo

Nothing here needs a teammate. One offline player is chased, outruns the leash or steps into the water, and sees the tell; sees the claws before every pinch and the fin before a strike; and sees the wildlife go off ahead of a raid, a boat, a squad or a shark. The pack call needs a second *creature*, not a second player. Tests run with exactly 1 offline player (`test_creature_tells.gd`, `test_creature_tell_look.gd`, `test_wildlife.gd`), plus one host-and-client file (`test_creature_tells_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Land crab leash, tell, rest | 6 tiles, 1 s, 2 s | `creatures/land_crab.tres` |
| Land crab pack call | 5 tiles, up to 2 | same |
| Raid crab leash, tell, rest | 12 tiles, 1 s, 6 s | `creatures/raid_crab.tres` |
| Raid crab pack call | 4 tiles, up to 3 | same |
| Reef shark leash, tell | 14 tiles, 1.5 s | `creatures/reef_shark.tres` |
| Windup drawn | crabs 0.6 s, shark 1 s | `windup_s` |
| Give-up sound | `compass_rattle` at -8 dB (crabs), none (shark) | `give_up_sound_id` |
| Scare radius | boat 12, soldier 9, raid crab 7, shark 6 tiles | `scare_radius_tiles` |
| Wildlife | 5 gulls and 7 sand crabs an island, 3 gulls at sea | `wildlife_tuning.tres` |

A raid crab walks 3 tiles/s, so its 7 tiles are a little over 2 s of warning; a soldier gives 2 to 3 s, the boat on its loop several, the shark 3 s.

## Calls made without the owner (review after playing)

1. The leash is measured on the creature (how far it has been drawn from where the chase began), not on the target, so a called packmate that starts farther away still runs its own leash.
2. A raid crab that gives up comes back after a rest instead of leaving for the night. Leaving for good would make one step into the water end a raid; holding at the waterline, as before, never showed a give-up. The old siege at a fire's light and at the raft is unchanged (HOLD).
3. A land crab's chase starts only after a pinch lands, never from walking past one, so a beach at night is not harder to cross than it was.
4. The gull's swoop has no freeze before it: it takes food and never hits, and a freeze would change when it steals. The patrol squad's 2 s capture touch already has its own cues (`guardacostas-capture`).
5. No cutter exists in the game yet; the patrol boat and its dinghy are the boats that scare wildlife. A cutter that is a creature with a `scare_radius_tiles` needs nothing more.
6. The give-up sound reuses `compass_rattle`, quieter. The wildlife's scatter has a sound field and no sound: there is no wing or scuttle cue in the bank.
