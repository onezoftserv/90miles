# Proposal: tomas

## Why

With Doctor Alfredo (`alfredo`) the lot holds six companions. `docs/CHARACTERS.md` lists El Viejo Tomás next: 80, on his third try after 1994 and 2005, found at a shipwreck on a reef. His skill is knowing the sea: he reveals every route off each island the moment he arrives. His need is his age: he walks at half speed, drinks 1.3 times as much, and will not set foot on a raft or a board ("Ni muerto."): only the boat, the turtle or the dolphins. His ending is a choice: on the last island he asks to stay; insist and he comes, at a cost; let him and he waves from the cay in every ending.

## What Changes

- **Tomás is content** (`resources/npcs/tomas.tres`, `dialogue/tomas_talk.tres`, `dialogue/tomas_libreta.tres`, `scenes/npc/looks/tomas.tres`). His rule stands him at the reef's guaranteed wreck, the empty raft (`balsa_vacia`), on island 3 to 5, chance 0.2, through the lot. His block: walk x0.5, thirst x1.3, vessels BOAT, TURTLE, DOLPHIN_POD (and CAR, when built), REVEAL_ROUTES_ON_ARRIVAL, a stay status, insist morale -20.
- **The lot of seven**: Dayana and El Chino 0.35, Yusnavy and Tania 0.25, Marisol, Alfredo and Tomás 0.2; seeds 1 to 400 meet 1/2/3 in 167/129/104.
- **Revealing routes**: `IslandRoutes.reveal_all` (host) marks every offered route discovered; the keeper calls it when a companion with REVEAL_ROUTES_ON_ARRIVAL joins or lands, and he names the routes he revealed over his head (new RPC `call_routes`, the names in each peer's locale).
- **The raft**: refused through the existing vessel list (`refuse_vessel`, both lines start "Ni muerto."). A raft that leaves without him leaves him behind for good.
- **Asking to stay**: new pure fields `CompanionData.stay_status_id`, `insist_morale`, `CompanionStatusData.stays_behind`. On reaching the journey's last island he takes his `quedarse` status (walk 0, boards nothing), asks (`ask_stay`) and his badge says "Se quiere quedar" (need STAY). A talk insists (`insisted`): the status goes and every living player loses 20 morale. A route leaving without him lets him stay: new end state `EndingRoleData.NpcEndState.STAYED` (flag `companion_tomas_stayed`), counted neither saved nor lost, so it never costs *Todos*.
- **The endings**: arrived, his line ashore (*Todos*' `beach`, *Los que llegamos*' `pier`); lost, his cap on the empty chair; stayed, a new `wave` slot right after the title of all four endings.

## Solo

One offline player meets him at the empty raft, keeps him, hears him name the cay's hidden routes, sees the launch prompt name him for the raft, takes the boat with him, hears him name the next cay's routes, hears him apologise to Marisol's belly when she travels too, reaches the last island where he asks to stay, insists (20 morale) and lands with him: *Todos*, with his line ashore. Letting him stay instead gives *Solo* with his wave and no loss. The raft leaves him behind (his cap on the chair), and thirst kills him. `test_tomas_solo.gd` plays it through the real shell on real reef cays; `test_tomas.gd` holds the pure rules, the lot and the endings; `test_tomas_net.gd` checks the reveal heard on a client, the badge, a client's insistence and the STAYED record.

## Out of scope

- *El pilote* (the piling off the final sandbar, an island event only in the design docs); his lines about it wait for it.
- A board route and the almendrón (car) route (his vessel list already names the car).
- AI lines (handwritten in v1).
