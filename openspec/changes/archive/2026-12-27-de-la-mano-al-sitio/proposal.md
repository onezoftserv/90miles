## Why

Eight players filmed the game (2026-12-23) and wrote down each moment where something happens without moving. Several were the same one: what a player gives, sets down or builds is simply there. The first materials at the raft's site stood in it in one frame, with the arms down; a raw fish was on the spit the frame after it was in the bag, while the way back, off the fire, flies. A thing set down with G came up across the face or the back of the head and slid down the body. The heap of materials became half a raft in one frame. A locker was finished 18 px from the frame where it had been built, with its dust at the old place. Whoever built the raft hammered at a bare corner post with the raft behind their back. And a player who had just laid a job on the raft, with none of its materials, stood there hammering at an empty frame.

## What Changes

- **What is put in goes out of the hands.** Materials into a site or a raft job, food onto the sticks, the pot onto the fire and what goes into it, fish onto the drying rack, a stack into the raft's locker, wood into a fire or a stove, bait into a nasa: one picture a kind, a few frames apart, flies from the hands to the very place it will lie, the body bends to it, and only when it lands is it drawn there. On a site it raises a small puff. Every peer sees it.
- **A thing set down goes down at the side the body faces**, out of low hands, with the body bent: beside it, before it, or behind it when it faces away from us. The same for a whole stack, for a torch, a trap or bait set down, and for what a full bag lets fall.
- **Whoever works on the raft faces the raft**, a companion who helps too: they aim at the nearest point of the picture's middle row.
- **Half a raft lands** with the puff a finished build has, and both puffs open under the raft as it is drawn and as wide as it is.
- **A raft job's frame stands where its finished thing will stand**: the locker's and the stove's beside the raft, a deck fitting's on the deck. Its dust opens there and the locker or the stove lands in it.
- **A body that stands still on its feet works while the job goes on, and only then**: a job that waits for materials or for strength is not hammered at.
- A structure's shadow is always under it, also in the frame in which it first gets one while the work shakes it.

## Impact

- Specs: art-pass ("What is put in goes out of the hands" added; "Raft site and raft", "Body gestures" modified), crafting-inventory ("A finished build puffs and lands", "Setting a stack down" modified), escape-routes ("Raft jobs are shared" modified).
- Code: one new small file, `PutFly` (`game/scenes/items/put_fly.gd`); a few lines in `CoopSession`, `BuildSite`, `RaftJob`, `Raft`, `RaftPoint`, `StructureLook`, `RaftPieces`, `BuildPuff`, `RaftFittingsLook`, `Asador`, `Caldero`, `Tendedero`, `RaftLocker`, `RaftStove`, `Fire`, `Nasa`, `WorldItem`, `SetDown`, `Crafter`, `BodyTask`, and in what reads them: `WorkFx`, `MeterWhy`, `FireLook`, `HelpingHand`, `CompanionLook`.
- Drawing only, but for two things the host decides: the spot where a stack set down lies is looked for on the side the player faces first, and a fitting's job stands where the fitting will (it is still in reach from everywhere it was).
- Over the network: one small reliable message for each thing put in (where, which kinds, how many were there), as a pick-up already sends; the pick-up a player lays names who laid it. Nothing is saved.
