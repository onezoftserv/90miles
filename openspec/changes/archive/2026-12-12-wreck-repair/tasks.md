# Tasks: wreck-repair

Built on 2026-12-12 in the shared checkout, after `tarp-sail`.

## 1. Data
- [x] 1.1 `CareStepData` (`game/scripts/data/care_step_data.gd`); `RouteData.care_steps`, `care_units`, `care_items_at`, `care_prompt_at`; `RouteData.island_finds` as an item reference
- [x] 1.2 `game/resources/routes/wreck_repair.tres` (SIGHTING `lancha_varada`, bail 10 s, 4 nails, 2 resin, oar or drum; finds 4 nails, 2 resin, 1 drum; all within 6; BOAT 200 not kept; 60–75 s; threats, sharks, squall ×0.5)
- [x] 1.3 `reef_traps.tres`: a `wreck_repair` row (weight 1, with a hint)
- [x] 1.4 `hud_text.tres`: the five prompts and "la lancha"

## 2. Code
- [x] 2.1 `RouteSighting` (logic only): FEED over every care unit, the step's prompt, offered only with a step item, the first carried step item taken
- [x] 2.2 `RouteFinds` and its call in `SandbarIsland.place_pickups` (host only, after the food)

## 3. Tests
- [x] 3.1 `test_wreck_repair_route_solo.gd` (6, exactly 1 player offline): data and words, the reef roll, placed in the water and found by sight, the parts laid on walkable land, bailed by a real hold then nails, resin and the oar (the drum kept) and sailed alone, half a squall's hit and nobody dumped, and through the shell: the laid parts picked up, repaired, sailed and landed on the coast cay
- [x] 3.2 `test_wreck_repair_route_net.gd` (host and clients): the care and the step's prompt reach a client and a joiner, a client lays no parts, a client's launch takes all three and the wreck is gone for everyone
- [x] 3.3 Re-pinned with a comment: the reef's route rows and hashes (with `gulf-stream`)

## 4. After
- [x] 4.1 Wreck art at the sighting and a launch hull at sea (`deriva-a-la-vista`)
- [x] 4.2 A wreck POI with its own placement, once rolled routes force their starter POI (`el-varadero`, 2026-12-12: the haul-out on the beach; no mangrove chain exists, so mangroves stay out)
