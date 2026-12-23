## Reference games

`reference/` is not cloned where this was written, so Shattered Pixel Dungeon, Brogue CE and DCSS were not read for this change, and no wiki page of Don't Starve Together was opened. Nothing is borrowed: every item makes the game do, or say, what it already promised in its own words.

## Decisions

- **Code or words?** Where the promise is good and the code falls short, the code moves (the trades, the pliers, the lighter, the photo, the maracas, the marks). Where keeping the words would mean a new rule or another price (an hour for the dew, salt for the salting, a use for a compass alone), the words move.
- **One pace for repairs (`RepairWork`).** The factor is not a new number: it is `Crafter.mend_factor()`, what the same player already does to the raft's plain mend. So the Médico's and El Recomendado's manías, which say they mend slower, are paid at the well and at the wreck too, and the Médico's line lost "the raft's" from its text. It is read from state the owning peer holds, so a client's ring is the host's hold and nothing is sent.
- **Everything multiplies**, as at the raft: oficio × Construcción × song, the pliers' half, the companion's factor. A Mecánico with pliers beside Papo fixes the 6 s well in 0.75 s. That is a lot, and it takes three things to come together; a cap would be one more rule nobody is told.
- **The almendrón's shaft** keeps its own tool verb's time, with no second half for the pliers; the player's own pace does count.
- **The tool in hand wins, even the slow one.** A player who holds the flint is saving the lighter. With neither in hand the quickest works, since nobody carries a lighter to wait ten seconds.
- **Quiet steps, not a quiet world.** NOISE_RADIUS multiplies what the player's body does: steps, blows and now a forced lock. What a thing does by itself (the guamo, the maracas, an engine, a falling wall) sounds the same for everyone.
- **The maracas' reach is the botija's**, 5 tiles, less than the song's 8: the song stays the Músico's own.
- **The photo slows all Ánimo that wears away**, in `wear()`, and nothing that is taken at once (a fright, a death).
- **"cortar a cuchillo", "do knife work".** The same words stand after "Sirve pa'", "Con qué", "pide con qué" and "Te falta con qué", so they were chosen by reading the four sentences in both languages. "Sharpen a blade" sent people to look for a stone.
- **The tip says "up to twice"**: raw fish, crab, hutía and iguana keep 900 s and roasted 1800 s, but turtle eggs keep 1200 s raw. Changing the eggs for a tip was not worth it.
- **The libreta does not ask what you came in.** Marking lines by vessel would need a new fact in every pool. Four stop lines and one of mourning were rewritten to be true for a swimmer; the two for a worn raft keep the raft, because they are only picked with that raft on the beach.
- **A landing without you still counts.** What is counted does not change (the owner's rule: a party lands together); only the words stop saying "llegaste".
- **The perk marks what the words say**, so the crab going for food on the ground is no longer marked: with somebody near it the next state is the claws, and those are.
- **What was kept before.** Raw hutía and iguana did not spoil until now, so a run kept by an older build has them with no freshness, and that read as podrida. A stack now writes down whether its item spoiled when it was kept (`RunSnapshot.SPOILS`), and one that says no comes back fresh. Files from before the mark cannot tell a rotten fish from it, so that fish comes back fresh too, once: better than a bag that rots while the game is closed.
- **The Músico builds at 0.9 instead of 0.8.** The song and the maracas were never played by the bot, so every table before this one measured a Músico without his music; with it played he still won 16 careful solo runs of 40 where the other oficios won 22 to 30, because his slow hands miss the first tide and the guard is there for the next one (caught by second 428 in 13 of 40). At 0.9 and playing he wins 24 of 40 on the same seeds and is not caught that early in any. The song still has to be played to come out ahead: 0.9 × 1.25 is a little better than anyone, 0.9 alone is a little worse. Seeds 1 to 40, `--policies=attentive --party=1 --sight=11`, main 8d7331fd. On main bd2085ec with this change, after the healing, the ropes and the boat tow came in, he wins 27 of 40 and the Pescador 28 of 40, and neither is behind the other.
- **The bot plays his music.** `RunBot` steps the `Sabor` and shakes the maracas before it builds, when there is a song to play and no patrol boat within the noise. A table that leaves out what an oficio is for says nothing about that oficio.
- **Five tiles is under the patrol's ear.** A forced lock carries 10 tiles and the patrol only heeds noises of 8 or more (`noise_alert_min_radius_tiles`), so no guard comes for a lock the Ex-militar forces; the animals still hear it at 5. The prompt still says it sounds, because it does.

## Notes for the archive

"Stirred in steps", "A background's manía", "What the run won" and "Oficio and look from the summary" are written here on top of `cada-bicho-en-su-ley`, `el-aire-de-todos`, `el-premio-en-la-mano` and `antes-de-zarpar`, which are merged and not archived yet: archive those first. `lo-justo` carries an older "The libreta's words": it goes before this one too, or its text comes back over this one's.

## Solo

Every rule holds with exactly one player, offline, and has a test there. The two that need somebody else say what a lone player gets: a lone Mecánico starts the motor himself, and the maracas lift the one who plays.
