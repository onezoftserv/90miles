# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `ConsignaData`, `ConsignaTable`, `resources/consignas.tres`: ten invented slogans es + en, each with its mark; the sign's, the note's and the libreta's words; the cache's contents. Verified by `test_las_consignas.gd` (the slogans are data in both languages, each with its mark; every text fits the sign note).

## 2. Rules and host

- [x] 2.1 `ConsignaKeeper.spots`: the seeded pick of cells, slogans and order. Verified by `test_las_consignas.gd` (where they go is a pure pick from the seed).
- [x] 2.2 `ConsignaKeeper` (role "Consignas"): `place` to every peer and joiner, the signs and the note. Verified by `test_las_consignas.gd` (solo: the island carries slogans and a found note).
- [x] 2.3 Reading through the sign note, `read` checked on the host, `keep` and the libreta. Verified by `test_las_consignas.gd` (solo: a slogan read in the sign note is kept by the libreta).
- [x] 2.4 The order, `reveal`, the cache as a `BuriedCache`, `set_dug`. Verified by `test_las_consignas.gd` (solo: out of order is harmless and the order shows the cache).
- [x] 2.5 Host and client: `test_people_wave3_net.gd` (the client's readings are counted on the host, the cache shows on both, the client's libreta keeps its own).

## 3. Left open

- [ ] 3.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 3.2 A libreta page that lists the slogans kept apart from the island lines (they are ordinary entries now).
- [ ] 3.3 Slogans on a second island, or different pools per island.
- [ ] 3.4 A sound when the cache shows.
