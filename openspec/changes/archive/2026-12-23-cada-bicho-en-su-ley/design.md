## Decisions

- **D1. The soldier keeps its captive through RETURN.** It walks at drag speed, seats them at the dinghy, and does not count as back until it has.
- **D2. A brain says whether it is after somebody** (`CreatureBrain.is_after_someone`): the ambushers, the school, the nest guard and the hammerhead keep their victim outside `chase_target`.
- **D3. The shark's blow is its own rule,** as the tiger's is: `chase_target` can outlast a chase, so the base rule would do nothing. A nose hit's or a noise's flight is not cut short.
- **D4. The creature remembers the stack it took** (`Creature.carry`), one per item, freshness averaged as the bag does.
- **D5. Feeding takes from the hand** with `Inventory.take_from_hand`; `inventory.gd` is unchanged.

## References

This only restores rules already decided, so no idea from the reference games is borrowed or rejected.
