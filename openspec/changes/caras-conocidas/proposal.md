# Proposal: caras-conocidas

## Why

Papo, Dayana and El Chino are drawn from generic pack heads (`hair_4`, `hair_5`, `hair_7`) in colours close to the players'. Papo and Dayana both have orange hair, and Papo's cornflower shirt sits next to slot 1's azul. None of the three looks like the person `docs/CHARACTERS.md` describes ("Rescued balseros"): Papo is 52, a former mechanic for the state bus company; Dayana is a 29-year-old nurse from Holguín; El Chino is 34, sold black-market internet cards and got his nickname at school in Havana's Chinatown. He is not Chinese. On the island, in the talk panel (the standing frame is the portrait), seated on the crossing's deck and swimming beside it (a-bordo), a player should know each of them at a glance and never mistake them for a teammate or for each other.

## What Changes

- **A head of their own.** Each companion wears a new hair-layer part: `hair_papo` (bald crown, grey sides, grey moustache), `hair_dayana` (dark brown hair up in a high bun with a pink tie) and `hair_el_chino` (a pink cap worn backwards with a white brim, and dark glasses). They are drawn in master palette colours by a new tool, `tools/art/companions.py`, from a text recipe, `tools/art/companions.json`. The recipe holds each part's frame 0 per facing. The walk is frame 0 raised by the body's bob, the crouch, swim, downed and dead cells come from `poses.py`, and the part is rimmed in black over `body_man`. The same method rebuilds six tracked pack hairs pixel for pixel, and that proof is tested.
- **Clothes of their own.** New clothing ramps from the master palette: mechanic's navy for Papo, scrubs teal for Dayana, a loud purple and pink for El Chino. Each reads apart from the four slot colours, the soldiers' olive and each other.
- **Data only in the game.** The three `.tres` parts sit beside their PNGs in `assets/art/characters/parts/`, and `scenes/npc/looks/{papo,dayana,el_chino}.tres` point at them. No script logic changes. `LookComposer` finds a part by id, and `NpcLookData.frame_of` and `pose_frame_of` draw the new heads in every pose.

## Solo

Drawing only: no rule, meter or message changes, and nothing needs a teammate. One offline player meets Papo by the wreck drawn with his own head, sees the same figure in the talk panel, and sees all three seated or swimming on a crossing in their own looks. `test_caras_conocidas.gd` checks the looks and plays the solo meeting through the real shell.

## Out of scope

- Dayana's splint drawn while her ankle is broken (a look that follows a status; follow-up).
- A tracksuit outfit part for El Chino (the tee keeps its cut; only its colours change), and Papo's flask as an item part.
- Heads for the companions not built yet (Marisol and the rest).
- Any lobby that lets players pick these parts. No player look names them, and a test holds that.
