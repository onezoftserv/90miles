# otro-cartel: another sign on the next island

## Why

The first two islands of a run dress their far ground from the same six scenes, three of which carry words: the camp of the ones who left, the stranded boat and the raft for sale. Dealt for 100 run seeds (2026-12-22), 82 runs stand one of the three on both islands, with the same sign: *YOLANDA* wrecked twice, the same family that left with the new moon. The scenes themselves read well twice (people camp, boats are wrecked), but the same words tell the player that nobody was ever there, in the first half hour of the run.

## What Changes

- The three scenes have three signs each. The run seed rolls which comes first and the next island takes the next, so the two islands never say the same.
- A paraje may list further signs in its data (`more_signs_es`, `more_signs_en`). With none, every island says its one sign, as now.
- What the scenes hold, where they stand and how often stays.

## Capabilities

### New Requirements

- `island-generation`: "Another sign on the next island".

## Impact

- `ParajeData.more_signs_es`, `more_signs_en`, `sign_on()`; `ParajeDresser`; `campamento.tres`, `bote_varado.tres`, `se_vende_balsa.tres`.
- Balance, saves and the network: none. The sign's text is part of the dressed island's text, which a joining player already gets.
