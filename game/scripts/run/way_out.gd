class_name WayOut
extends RefCounted
## la-libreta-contesta: what the libreta answers a stuck player ashore, read from what this peer
## already has: what the raft still takes, counted over the whole build with what is laid down and
## what they carry (the objective row counts only the stage under way), and the hint of every other
## way off this island that was found, which the notice row shows once and is gone, and the carrier that
## brought the party, where it floats still (cada-tabla-su-aleta). Reads only, the
## same with exactly 1 player offline.

const ROUTES_PATH: NodePath = ^"Routes"


## The lines for `peer`'s player in `session`, top first; empty at sea or with no way off to speak of.
static func lines(session: CoopSession, peer: int, layout: IslandLayoutData, text: HudText, locale: String) -> PackedStringArray:
	var shown := PackedStringArray()
	if session == null or not is_instance_valid(session) or session.off_island(peer):
		return shown
	var raft: String = raft_line(session, peer, layout, text, locale)
	if not raft.is_empty():
		shown.append(raft)
	var routes := session.get_node_or_null(ROUTES_PATH) as IslandRoutes
	if routes == null:
		return shown
	var beached: String = routes.beached_line(locale)
	if not beached.is_empty():
		shown.append(beached)
	for id: StringName in routes.told:
		# lo-que-ya-se-fue: the boat that left, or that the hurricane took, is struck off.
		if routes.has_gone(id):
			continue
		var hint: String = routes.hint_of(id, locale)
		if not hint.is_empty():
			shown.append(hint)
	if routes.has_untold():
		shown.append(text.line(&"way_out_more", locale))
	return shown


## "La balsa: 2/2 Cámara, 3/6 Madera de la costa, 1/3 Soga"; once nothing is missing, what the
## objective row says to do with it; "" on an island with no raft.
static func raft_line(session: CoopSession, peer: int, layout: IslandLayoutData, text: HudText, locale: String) -> String:
	var site := session.get_node_or_null(Objective.RAFT_SITE_NAME) as BuildSite
	var body := session.body(peer)
	var counts: PackedStringArray = []
	if site != null and not site.built and site.recipe != null:
		counts = counts_of(site, body.inventory if body != null and not body.meters.dead else null, text, locale)
	if not counts.is_empty():
		return text.line(&"way_out_raft", locale) % ", ".join(counts)
	var goal := Objective.from(session, peer, layout, text, locale, false)
	return "" if goal.step == Objective.Step.NONE else goal.line


## Every input of `site`'s recipe as have/need with its name, what is laid down and carried together;
## empty once all of it is there.
static func counts_of(site: BuildSite, inventory: Inventory, text: HudText, locale: String) -> PackedStringArray:
	var counts := PackedStringArray()
	var short: bool = false
	var format: String = text.line(&"carried", locale)
	for id: StringName in site.recipe.inputs:
		var need: int = site.recipe.inputs[id]
		var have: int = mini(site.deposited.get(id, 0) + (inventory.count_id(id) if inventory != null else 0), need)
		short = short or have < need
		counts.append(format % [have, need, HudText.item_name(id, locale)])
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		var need: int = site.recipe.input_tags[tag]
		var have: int = mini(site.tags_deposited.get(tag, 0) + (inventory.count_tag(tag) if inventory != null else 0), need)
		short = short or have < need
		counts.append(format % [have, need, text.tag_name(tag, locale)])
	return counts if short else PackedStringArray()
