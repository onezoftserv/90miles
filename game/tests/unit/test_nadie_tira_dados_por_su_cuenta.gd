extends GutTest
## la-misma-suerte (core-services "No roll without a seed"): no script of the game asks the machine's own dice, or
## makes dice and gives them no seed, but the few written down here with the reason. What changes a run asks
## RunDice, SeaDice or dice seeded from the run's number; only what is drawn, heard or read and changes nothing may
## roll by itself. Neither the game nor its bots seed the machine's dice. The same with one player.

const ROOTS: Array[String] = ["res://scripts", "res://scenes"]
const BOTS: Array[String] = ["res://tests/helpers/run_bot.gd", "res://tests/helpers/pad_bot.gd"]
## File -> [how many lines of it may, why]. The count is part of it, so a second roll in a listed file is seen too.
const MAY: Dictionary[String, Array] = {
	"res://scripts/run/run_dice.gd": [1, "the run's dice themselves, in a test or a dev scene with no run"],
	"res://scenes/shell/game_shell.gd": [1, "the choice of the run's number"],
	"res://scripts/net/friend_door.gd": [1, "which port a friend's door tries"],
	"res://scripts/world/weather_cycle.gd": [1, "a sky with no run number (a dev scene); a run's weather is dealt by roll_seed"],
	"res://scenes/shell/load_wait.gd": [1, "which line is read while it loads"],
	"res://scripts/animo/cangrejos.gd": [1, "which joke a crab tells"],
	"res://scripts/net/suertes.gd": [1, "what the loser of rock, paper, scissors says"],
	"res://scripts/art/body_gesture.gd": [1, "drawn: when a body blinks and looks round"],
	"res://scenes/art/work_chips.gd": [1, "drawn: the chips that fly"],
	"res://scenes/art/work_fx.gd": [1, "drawn: which way a thing wobbles"],
	"res://scripts/autoload/audio_manager.gd": [1, "heard: a sound's take and pitch"],
	"res://scripts/audio/company_sounds.gd": [1, "heard: when a sleeper snores"],
	"res://scripts/audio/corner_sounds.gd": [1, "heard: a swimmer's splashes"],
	"res://scripts/audio/island_sounds.gd": [1, "heard: the gusts"],
	"res://scripts/audio/run_sounds.gd": [1, "heard: thunder and the fog horn"],
	"res://scripts/audio/sea_sounds.gd": [1, "heard: the sea's own noises"],
	"res://scripts/audio/tune_turns.gd": [1, "heard: which tune its turns begin at"],
	"res://scripts/audio/vitrola.gd": [1, "heard: the next song and its gap"],
	"res://scripts/audio/world_sounds.gd": [1, "heard: the gaps between voices"],
}

# A call by its bare name (`dice.randf()` is a die somebody made), or a list shuffled by the machine.
var _loose := RegEx.create_from_string("(?<![\\w.])(randf|randi|randfn|randf_range|randi_range|randomize|seed)\\(|\\.(randomize|pick_random|shuffle)\\(")
var _made := RegEx.create_from_string("RandomNumberGenerator\\.new\\(")
# The name a new generator is put under: `var a :=`, `var a: RandomNumberGenerator =`, `a.b =`, `a[key] =`.
var _named := RegEx.create_from_string("(\\w+)(?:\\[[^\\]]*\\])?\\s*(?::\\s*RandomNumberGenerator\\s*)?:?=\\s*RandomNumberGenerator\\.new\\(")
var _seeded := RegEx.create_from_string("(\\w+)(?:\\[[^\\]]*\\])?\\.(?:seed = |randomize\\()")


func _scripts_under(root: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub: String in DirAccess.get_directories_at(root):
		found.append_array(_scripts_under(root.path_join(sub)))
	for file: String in DirAccess.get_files_at(root):
		if file.ends_with(".gd"):
			found.append(root.path_join(file))
	return found


# The lines of `source` that ask the machine's dice; and those that make a die whose own name is seeded fewer times
# than it is made (a die put under no name is one of them).
func _rolls_in(source: String) -> Array[int]:
	var lines: Array[int] = []
	var makes: Dictionary[String, Array] = {}
	var seeds: Dictionary[String, int] = {}
	var number: int = 0
	for line: String in source.split("\n"):
		number += 1
		var code: String = line.get_slice("#", 0)
		if code.strip_edges().begins_with("func ") or code.strip_edges().begins_with("static func "):
			continue
		if _loose.search(code) != null:
			lines.append(number)
		if _made.search(code) != null:
			var named: RegExMatch = _named.search(code)
			var die: String = named.get_string(1) if named != null else ""
			if not makes.has(die):
				makes[die] = []
			makes[die].append(number)
		var seeded: RegExMatch = _seeded.search(code)
		if seeded != null:
			seeds[seeded.get_string(1)] = seeds.get(seeded.get_string(1), 0) + 1
	for die: String in makes:
		for line: int in makes[die].slice(seeds.get(die, 0)):
			lines.append(line)
	lines.sort()
	return lines


func test_no_roll_of_the_game_is_without_a_seed() -> void:
	var problems := PackedStringArray()
	for root: String in ROOTS:
		for path: String in _scripts_under(root):
			var lines: Array[int] = _rolls_in(FileAccess.get_file_as_string(path))
			var may: int = MAY[path][0] if MAY.has(path) else 0
			if lines.size() > may:
				problems.append("%s:%s asks the machine's own dice (RunDice deals a run's)" % [path, ",".join(lines)])
			elif lines.size() < may:
				problems.append("%s is written down for %d and has %d" % [path, may, lines.size()])
	assert_eq(problems, PackedStringArray())


func test_every_name_on_the_list_says_why() -> void:
	for path: String in MAY:
		assert_true(FileAccess.file_exists(path), path)
		assert_false(String(MAY[path][1]).is_empty(), path)


func test_the_bots_do_not_seed_the_machines_dice() -> void:
	for path: String in BOTS:
		assert_eq(_rolls_in(FileAccess.get_file_as_string(path)), [] as Array[int], path)


func test_somebody_forgets() -> void:
	assert_eq(_rolls_in("func a() -> void:\n\tif randf() < 0.5:\n\t\tpass"), [2] as Array[int])
	assert_eq(_rolls_in("var at: int = spots.pick_random()"), [1] as Array[int])
	assert_eq(_rolls_in("var dice := RandomNumberGenerator.new()\nvar x: float = dice.randf()"), [1] as Array[int])
	assert_eq(_rolls_in("var dice := RandomNumberGenerator.new()\ndice.seed = 7\ndice.randi_range(0, 1)"), [] as Array[int])
	# One die seeded twice does not stand for another nobody seeded.
	assert_eq(_rolls_in("var a := RandomNumberGenerator.new()\na.seed = 1\na.seed = 2\nvar b := RandomNumberGenerator.new()"), [4] as Array[int])
	assert_eq(_rolls_in("return RandomNumberGenerator.new()"), [1] as Array[int])
	assert_eq(_rolls_in("streams[id] = RandomNumberGenerator.new()\nstreams[id].seed = 3"), [] as Array[int])
	assert_eq(_rolls_in("stove.seed(crossing, state)\n## randf() in a comment\nfunc seed(crossing: Crossing) -> void:"), [] as Array[int])
