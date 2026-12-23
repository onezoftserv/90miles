## Context

`docs/v2/steam.md`, "What v1 has to change", has the whole reasoning. Both sides run `NetVersion.compare` on the other's hello, and each decides for itself.

## Decisions

- **D1. The newer copy decides, and says so.** Only the newer one can know whether the two were tried together. Its list travels in the hello, so both sides read the same two lists and answer the same. If only one side let the other in, the other would wait ten seconds and read that the line was lost.
- **D2. A named release is believed, and its stamp is not compared.** The stamp may differ for a reason that does not matter. Comparing it on one side only would break D1, and on both it would freeze today's stamp into v1.
- **D3. Not a wider stamp.** Each guest works out a lot by itself from the seed and its own files (the journey, what appears by chance, lists sent by position) and nobody notices when it comes out different. A stamp that covered all of it would change with nearly every fix, and the one inside v1 could never be corrected.
- **D4. The list is written into one build, never into the source.** If it lived in the source, every later release would go on naming a copy nobody had tried it with. Forgetting it is safe: that build meets only itself.
- **D5. The copy from the source keeps today's rule** (its number is the start of a build's, and the stamp decides), because it is how the owner tests.
- **D6. 4096 bytes and 64 names.** The limit of a copy handed out is fixed for ever, so it is generous; what it does not know in a hello it skips, as before.

- **D7. What each program deals by itself is compared too, and the run goes to the shore.** Two copies with different journeys played two islands together with no complaint, because the host says where to go. So in the co-op run every program now writes down the journey and the set pieces it dealt from the seed, the same for 500 other seeds as one number, and its stamp, and the first comparison fails if they differ. (One seed was not enough: a set piece made a hundredth less likely deals that run alike nearly always, and 500 catch it for every piece.) The rest of a release's differences show only where they are used, so `check.py --with` plays every island, twice. The run is the one of the newer checkout, mounted over both programs.

## Left for the first release that names an older one

The run compares the stamp, the journey and the set pieces. It does not compare the synced properties, the version of Godot, the islands' own generation beyond the ones it visits, or the lists sent by position. Whoever names a release still reads what changed between the two commits (`docs/v2/steam.md`, "When a release may name an older one").

## References

- Don't Starve Together (`docs/REFERENCE_DST.md`, "Client-hosted and dedicated servers", "Crossplay and platform accounts"): our notes do not say what it does when two copies differ, so nothing is borrowed. Shattered Pixel Dungeon, Brogue CE and DCSS have no play between two copies: not consulted.
