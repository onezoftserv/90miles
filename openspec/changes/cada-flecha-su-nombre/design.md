## Context

Four things draw an arrow or a sign at the picture's edge: `SiteArrow`, `TeammatePointers`, the two `EdgeSign`s (`SmokeSigns`, `InlandSign`) and `AparecidosView`, which draws one that is not true. Each had its own idea of what may not be covered.

## Reference games

- **Shattered Pixel Dungeon** (`ui/Compass.java`): one arrow, in a corner of its own, so nothing ever meets. Rejected: ours says the way by where on the edge it stands, and with four players there are up to six of them.
- **Brogue CE** (`brogue/IO.c`, `getCellAppearance()`, which picks another look for a monster while the player hallucinates): what a hallucination shows is drawn by the very rules of what is there, and that is why it works. Borrowed: the false arrow asks the true one.
- **DCSS** (`mon-info.cc`, `get_monster_info()`): who is in view is named in a list, not on the map. Ours has one too, the crew list; the arrow is for who is not in the picture.
- **Don't Starve Together** (wiki, "Sanity"; `docs/REFERENCE_DST.md`): what the mad see stands among what is real. The idea was borrowed in `animo-tiers`, and it only holds while nothing gives it away.

## Decisions

- **D1. One place for the arrow and the false arrow** (`SiteArrow.places_of`). The false one goes where a window takes the true one away: until now it was drawn over the words. It is away under a list and at sea too. What else stands at the edge knows nothing of it and does not move for it: it is the false one that steps, and with no place it is not there. The true arrow is the exception: two side by side that say the same would give the false one away, so it lies on the true one, as it always did, or is not there if it would only touch it.
- **D2. The picture is looked at step by step.** In a corner it changes from under the arrow to beside it.
- **D3. Names before strips.** An arrow looks for a place clear of both, then of the names alone, and then it stays: who it is matters more than how they are, and the way more than either.
- **D4. An arrow steps for its short name, not for its whole one.** Friends who walk together go the same way, and steps as wide as a name would send the arrows apart, each saying a way that is not theirs. The short name is what each needs at the least. All the arrows are placed first, whoever is down before the rest, and then the names, in the same order: whole where there is room beside the others' letters. A first try placed each fallen friend's arrow by the whole name, and with two long ones the third arrow went six steps off or had none.
- **D5. The steps are the ones there were** (six of 11 px each way). Of "Balsera", "Balsero" and "Balsera", the names the game gives, the short name is the whole word, and in one row at the top only some of them have room. The crew list says the rest.
- **D6. The smoke keeps off the names, but not at any price.** It is alive for as long as nobody has met those people, and a friend may stand at the edge all that time: with no place beside them it stays.
- **Solo.** One player offline has no name over anybody: every arrow and sign stands where it did. What is new for them is that the false arrow no longer lies on their own words.
