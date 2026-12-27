## Context

Each peer works its words out from what the host sends. Two screens differ when the word depends on something each peer holds by itself (a pause of its own, a count of its own, a frame seen or missed), or when a line was written for the one it happened to and shown to all.

## Decisions

- **D1. A sweep is no sighting.** The boat's `squad_state` goes from out to none and out again in one step of the host when a sweep is due as the squad is back aboard. A client gets only the last. `LureWatch` now reads the cause of the alert that came with it: a sweep looks for nobody, so the guard did go back first. Rejected: holding the sweep back a step, which would change the guard's clock for the sake of a line.
- **D2. The counts are the host's, but not over a sentence.** The host's counts of who has said what come with its sky every few seconds. Taken while a sentence waited on the friend's screen, for a bubble to end or a window to close, they moved it to the next one. Each player's are taken when that player has nothing waiting there. Rejected: sending the number of each sentence said, one message a sentence for what a few seconds level by themselves.
- **D3. Whoever joins goes on from the most any friend has said.** From zero, a newcomer said word for word what a friend had just said, twice in one run. A set of two or three sentences came round to the friend's last one all the same, so the count steps past it. Hints that are said a given number of times a run start from none: they are for the newcomer.
- **D4. One watches, one lights.** By their place in the party, among those on their feet: the last hand watches and the first lights the fire. Whoever lies down until dark does neither, and then both are the other's. Whoever watches is the farthest along in everything else the row asks for, and the first is the one who has nothing to fetch most often. With two friends each has one of the two.
- **D5. Who was robbed is the news.** In place of the crew's own notice, not after it: a boat gone is of no use to a friend, an empty bag is. The robbed one keeps the crew's words. A robbery that found nothing names nobody.
- **D6. Held ashore is not aboard.** `CaptureScene.caught_at_sea` asks the crossing, not the captive flag, which both have by then.
- **D7. A talk outlives the body it began with, only when the speaker joins.** They now stand beside the player. It closes, as any talk, once the player is 3 tiles from where they were listening, or once the one who joined has left the island. Whoever leaves the island still takes their words along, as before.
- **D8. Told is told, for a day's walk.** What a companion says in a talk is left out of what it shouts on the same island. The friend who has not heard it hears it by asking, on the next island, or from another companion. Rejected: another wording for the shout, since two topics in three have only one.
- **D9. Thirst first.** A parched companion loses five times the health a hungry one does; the badge already said so.
- **Solo.** With exactly 1 player there is nobody to disagree with. `test_que_cuadre_solo.gd` says what changes and what does not.

## Reference games

- **Don't Starve Together**: every player reads the same announcement for what happens to one of them, with their name in it. Borrowed: the name, and one text for one event.
- **Shattered Pixel Dungeon**, **Brogue CE**, **DCSS**: one player, one log: nothing to agree with. DCSS's habit of saying a thing once and letting the player look it up is what D8 follows.

From memory: no source or wiki page was read again for this one.

## Risks

- With three friends the middle one is told neither to watch nor to light. They still have drinks, spares, food, the line and the coconut.
- A friend who never talks to a companion may miss a joke on this island. Nothing they need is only there.
