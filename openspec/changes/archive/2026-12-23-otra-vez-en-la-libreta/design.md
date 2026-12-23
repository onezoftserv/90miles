## Context

The libreta is local to a peer. `te-conozco` made its own pools pass over lines read in earlier runs (`Perfil.read_lines`). Notes about people and feats were left out: a person's note was picked by the run seed among two or three lines written for a first meeting, and a feat had one line.

## Decisions

- **D1. Who is known is what greets.** `Conocidos.of_profile` already says whom this player met in finished runs, and it is what makes Ramón say "you again". The notebook asks the same question of the same profile, so the two can not disagree.
- **D2. Memory by the line's id.** Notes go through `OtrosOjos.next_of` and `keep`, the memory of what this player says themselves. The pools of the stops keep `read_lines`, which already works.
- **D3. The place still comes from the seed.** The first line looked at is the seed's, as before, so two friends in one run write different lines and a run's first note does not change.
- **D4. A line is kept only when it is written.** `note` writes nothing for a dead player or a second time in a run; then nothing is remembered, or a feat done twice would skip a way.
- **D5. Each peer's notebook picks a feat's words.** The host still says which feat was done. The words are each player's own, as their notebook is.
- **D6. The promise is not passed over.** It is picked again from the seed when a kept run is opened, so a memory could change it halfway. Sixteen instead of eight halves how often it comes back.
- **D7. They never say how an earlier run ended.** The profile knows that they met, not what happened next, and a player may have landed.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- DCSS (`notes.cc` `take_note`, noted in `la-hazana`): an automatic note on a notable kill. Kept, with more than one sentence for it.
- Shattered Pixel Dungeon (`journal/Document.java` `isPageRead`, noted in `nadie-empieza-de-cero`): what was read is kept across runs. Borrowed for the notes.
- Brogue CE (noted in `la-hazana`): only notable kills get a line. Kept: no new feats.
- Don't Starve Together (wiki "Crabby Hermit", noted in `te-conozco`): a second set of lines for someone who keeps coming back. Borrowed for the notebook.

No code or text was taken from any of them.

## Risks

- A run kept by an older version opens on another promise once, because the pool is longer. Nothing depends on it.
- Up to about ten more places a run in the 600 lines a profile remembers.
