## Why

Who watched the filmed play saw five moments in which the thing somebody had just let go of was hidden: by their own body, by the fire's logs, by a box, or by the words that offered it. Everybody cooks on their first island, and the fish was behind the cook's head.

## What Changes

- **What cooks is on the flame's side.** A fire somebody stands on was drawn over their feet, but its sticks and its pot stayed behind their head. They come to the front with the flame, and so does what is on its way to them, also when they step onto the fire or off it meanwhile.
- **What is taken off comes from where it hung.** It started down at the logs, a jump from where it had just been seen. It leaves the bar, the pot's mouth or the rack's line.
- **What is set down on the way goes by the feet.** The hand it left stayed where the player had been, so who walked down the screen had it go up over the face. The hand goes on with them, lower in the water, and the thing falls first and goes across after.
- **The raft's box is on its own row.** The raft was sorted as one piece, by its own middle: the box covered whoever stood below it. Each part that stands up on the raft is sorted by its own foot now, the box opens round whoever is behind it, and what is stowed from right below goes in over the head.
- **The prompt keeps clear of what cooks.** From below a fire the place over the head is the place of the sticks. The words go over them, and over those of another fire near, and what they name keeps its yellow mark.

## Impact

- Specs: art-pass ("What is put in goes out of the hands", "What is won flies to the hands", "A raft ashore is underfoot", "What lies behind a big picture shows", "Nobody is lost behind a building" modified), crafting-inventory ("Setting a stack down" modified), inventory-hud ("The prompt never covers a player", "A fire underfoot is seen" modified).
- Code: `StructureLook`, `PutFly`, `WorldItem`, `CoopSession._let_go_of`, `TakeWatch` and `Interactable.use`, `Raft`, `RaftLocker`, `Asador`, `Caldero`, `FoodPoint`, `InteractPrompt`.
- Drawing only: no rule, number, message or text changes. With one player offline the same.
