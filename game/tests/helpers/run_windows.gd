class_name RunWindows
extends RefCounted
## toca-la-fila: opens each window that people and things open in a run, at the local player of `shell`, for a
## test or a picture of it. Every one stands at a node of its own, freed by `shut`.

const ALL: PackedStringArray = ["said", "trade", "choice", "piece", "locker", "dials", "sky", "note", "list"]
const GEAR: Dictionary[StringName, int] = {&"knife": 1, &"coco": 3, &"driftwood": 4, &"rope": 2, &"dry_grass": 1}

var shell: GameShell = null
var body: PlayerBody = null
var _made: Array[Node] = []


func _init(of_shell: GameShell) -> void:
	shell = of_shell
	body = shell.session.body(shell.session.multiplayer.get_unique_id())
	for id: StringName in GEAR:
		if body.inventory.count_id(id) == 0:
			body.inventory.add(id, GEAR[id])
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"coco":
			shell.hud.strip.select(index)
			body.held_slot = index


## The window called `which`, open; null when this island has none.
func open(which: String) -> Control:
	var hud: RunHud = shell.hud
	var keeper := NpcKeeper.of(shell.session)
	match which:
		"said":
			var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
			var states: Array[DialogueStateData] = NpcTalk.create(ramon, GameState.content).dialogue.states
			keeper.panel.play(ramon, [states[0].lines[0], states[0].lines[0]] as Array[DialogueLineData])
			return keeper.panel
		"trade":
			keeper.trade.panel.show_for(GameState.content.get_entry(&"npcs", &"tito") as NpcData, TraderData.of(&"tito"), body)
			return keeper.trade.panel
		"choice":
			var dayana := GameState.content.get_entry(&"npcs", &"dayana") as NpcData
			for state: DialogueStateData in NpcTalk.create(dayana, GameState.content).dialogue.states:
				if state.choices.size() > 1:
					keeper.choices.panel.show_for(dayana, state.lines[0].id, state.choices, body)
					break
			return keeper.choices.panel
		"piece":
			var site := SetPieceSite.new()
			site.setup(GameState.content.get_entry(&"set_pieces", &"balsa_en_la_sala") as SetPieceData, body.cell(), null)
			_stand(site)
			hud.set_piece_panel.show_for(site)
			return hud.set_piece_panel
		"locker":
			var locker := RaftLocker.new()
			locker.contents.slots.resize(6)
			for index: int in 6:
				locker.contents.slots[index] = InventorySlot.new()
			_stand(locker)
			locker.contents.add(&"coco", 3)
			locker.contents.add(&"rope", 2)
			hud.cajon_panel.show_for(locker)
			return hud.cajon_panel
		"dials":
			var box := DominoBox.new()
			_stand(box)
			var dials := DominoDialPanel.new()
			_made.append(dials)
			hud.add_child(dials)
			dials.bind(shell.session, hud)
			hud.follow_list(dials)
			dials.show_for(box, 4, 48.0)
			dials.show_result(PackedInt32Array([1, 2, 3, 4]), Vector2i(1, 2))
			return dials
		"sky":
			var sky := SkyPanel.new()
			_made.append(sky)
			hud.add_child(sky)
			sky.bind(shell.session, hud)
			hud.follow_list(sky)
			sky.show_sky(PolarisSky.make(LeccionTuning.standard(), 7, 0), 40.0, LeccionTuning.SkyMode.CHARTS, body, 48.0)
			return sky
		"note":
			for node: Node in shell.session.find_children("*", "Interactable", true, false):
				if node is IslandSign:
					body.global_position = (node as Node2D).global_position + Vector2(0.0, 12.0)
					hud.sign_note.open(node as IslandSign)
					return hud.sign_note
		"list":
			var bench := shell.session.get_node_or_null(^"HutWorkbench") as Workbench
			if bench != null:
				body.global_position = bench.global_position + Vector2(0.0, 14.0)
				hud.craft_list.open(bench)
				return hud.craft_list
	return null


func shut(window: Control) -> void:
	window.call(&"close")
	for node: Node in _made:
		node.queue_free()
	_made.clear()


func _stand(node: Node2D) -> void:
	_made.append(node)
	shell.session.add_child(node)
	node.global_position = body.global_position
