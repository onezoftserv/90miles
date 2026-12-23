## Reference games

- **Shattered Pixel Dungeon**: `Level.drop` in `Level.java` moves what would fall on a locked or a crystal chest to one of the eight cells round it. Borrowed: the same step, to the nearest free one instead of a random one.
- **Brogue CE**: `getQualifyingLocNear` with `T_OBSTRUCTS_ITEMS` in `Items.c`: a cell can be marked to hold no loose thing, and the thing goes to the nearest that can. The same idea.
- **DCSS**: things lie on a feature's cell and the pick-up and the feature have a key each; rejected, there is one press here.
- **Don't Starve Together**: `docs/REFERENCE_DST.md` has nothing on loose things under a built one; nothing taken.

## Decisions

1. **Move the find, not the post.** The post's cell comes from the shape of the island alone, so each peer puts it there with nothing sent.
2. **After the rolls**, for the finds and the caches alike, so that no other thing of any seed moves: seeds are shared, and `la-misma-mar` promises the same island.
3. **At the one door**: every pick-up of the game is laid through `spawn_pickup`, where what would rest in a bulkhead is already moved.
4. **The nearest free cell of the eight round it.** With none free it stays, since a find out of reach would be worse.

## Solo

The tests are one offline player: a find laid and one dropped at the post, and the press that is the post's.
