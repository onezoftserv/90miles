# lo-que-si-puedes: the button goes to what you can do

## Why
Played as a newcomer, I came to the raft's site with everything it needs and held [E]. A log lies inside the site on the first island, my bag was full, and the prompt was "Pick up Driftwood / Too heavy: drop something." I held it for forty seconds of midday sun, from three sides, until I had sunstroke. The raft was one step away and the button never reached it.

## What Changes
- A thing that does not fit in the bag comes after anything else in reach that answers.
- Alone, it still shows and still says why.

## Impact
- `interaction_picker.gd`. The host's press and every peer's prompt use the same pick, so they agree.
- Specs: crafting-inventory.
