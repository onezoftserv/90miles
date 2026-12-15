# Design: la-plaga

## Decisions

- **Numbers.** The bestiary's −2 energy a second would empty a full bar in 50 s; dusk lasts long enough that this would be the run's harshest drain. −0.5 energy and −0.5 Ánimo a second costs a careless dusk spent in the brush about a fifth of each, which is a reason to move, not a threat.
- **Dusk only.** Spawned when dusk begins, removed when night begins, so a night spent sleeping is not eaten away.
- **Where.** Over SCRUB and BEACH; the mangrove family joins when the islands thread's mangrove exists (a data row). The cloud does not drift with the wind (the bestiary's "drifts with wind"): a moving area would need its own sync; the wind already takes the squall.
- **Smoke.** The bestiary asks for "a fire with green leaves". Any lit fire's light is shelter here, because the fire already costs driftwood and shows to the patrol (the bestiary's own counter cost).
- **Sync.** The clouds are creatures, so every peer sees them through the spawner's existing sync; the drains are host-side meter changes, synced as every meter.

## Reference games

- Brogue CE: gas clouds that act on whoever stands in them (`updateGas`, `applyGasEffects`). Borrowed: an area effect per second of standing in it. Rejected: spreading and dissipating volume.
- DCSS: clouds (`cloud_struct`, `actor_apply_cloud`) with durations. Borrowed: a timed presence (dusk).
- Shattered Pixel Dungeon: `Blob` areas (toxic gas) that the player walks out of. Same idea.
- Don't Starve Together (wiki page "Mosquito"): mosquitoes in the marsh that drain health. Rejected: ours never take health and never chase; a pest, not a fight.
