extends GutTest
## la-pantalla-en-negro: a phone that comes back to the game and shows nothing gets its picture back by itself. The
## phone here is the engine's own drawing thread written down (4.7.2, GLSurfaceView.java's guardedRun), so the
## fault happens as it does on one.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)

var settings_path: String = UserTmp.path("test_la_pantalla_en_negro.cfg")
var window_size: Vector2i = Vector2i.ZERO


## Android and the engine on a clock of the test's.
class Phone:
	extends RefCounted
	var ms: int = 0
	var pictures: int = 0
	## How long each picture takes.
	var picture_ms: int = 16
	# What the drawing thread knows (the engine's names).
	var has_surface: bool = true
	var waiting_for_surface: bool = false
	var surface_is_bad: bool = false
	# The surface the thread draws on, and the one that is on the screen; 0 is none.
	var held: int = 1
	var shown: int = 1
	var made: int = 1
	var events: Array[Callable] = []
	# [when, what], in Android's thread.
	var errands: Array[Array] = []
	var visibility: Array[int] = []
	var _ends_ms: int = -1

	func parts() -> Dictionary:
		return {"runtime": self, "render": self, "view": self}

	func createRunnableFromGodotCallable(what: Callable) -> RefCounted:
		var errand := Errand.new()
		errand.what = what
		return errand

	func postDelayed(errand: Errand, after_ms: int) -> void:
		errands.append([ms + after_ms, errand.what])

	func queueOnRenderThread(errand: Errand) -> void:
		events.append(errand.what)

	func setVisibility(to: int) -> void:
		visibility.append(to)
		if to == PhoneSurface.VISIBLE:
			created()
		else:
			destroyed()

	func destroyed() -> void:
		has_surface = false
		shown = 0

	func created() -> void:
		made += 1
		shown = made
		has_surface = true

	func run(for_ms: int) -> void:
		for step: int in for_ms:
			ms += 1
			for errand: Array in errands.duplicate():
				if errand[0] <= ms:
					errands.erase(errand)
					(errand[1] as Callable).call()
			_draw_thread()

	func _draw_thread() -> void:
		if _ends_ms >= 0:
			if ms < _ends_ms:
				return
			_ends_ms = -1
			pictures += 1
			# eglSwapBuffers on a surface that is no longer there.
			if held != shown:
				surface_is_bad = true
		while not events.is_empty():
			(events.pop_front() as Callable).call()
		if not has_surface and not waiting_for_surface:
			held = 0
			waiting_for_surface = true
			surface_is_bad = false
		if has_surface and waiting_for_surface:
			waiting_for_surface = false
		if has_surface and not surface_is_bad:
			if held == 0:
				held = shown
			_ends_ms = ms + picture_ms


class Errand:
	extends RefCounted
	var what: Callable


func before_each() -> void:
	window_size = get_window().size


func after_each() -> void:
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	get_tree().paused = false
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _surface(phone: Phone) -> PhoneSurface:
	var surface := PhoneSurface.new()
	surface.phone = phone.parts
	surface.drawn = func() -> int: return phone.pictures
	surface.now_ms = func() -> int: return phone.ms
	return surface


# Out of sight and back; `away_ms` without a surface, and the thread hears that it is back as the engine tells it.
func _leave_and_come_back(phone: Phone, surface: PhoneSurface, away_ms: int) -> void:
	phone.events.append(surface.left)
	phone.destroyed()
	phone.run(away_ms)
	phone.created()
	phone.events.append(surface.came_back)


func _drawn_in(phone: Phone, for_ms: int) -> int:
	var before: int = phone.pictures
	phone.run(for_ms)
	return phone.pictures - before


# --- the fault ----------------------------------------------------------------------------------------

func test_the_engine_goes_black_when_both_come_in_one_long_picture() -> void:
	var phone := Phone.new()
	phone.run(100)
	phone.picture_ms = 900
	phone.run(100)
	phone.destroyed()
	phone.run(300)
	phone.created()
	phone.picture_ms = 16
	phone.run(1000)
	assert_true(phone.surface_is_bad)
	assert_eq(_drawn_in(phone, 60000), 0, "without the mend nothing is ever drawn again")


func test_a_quick_phone_never_meets_it() -> void:
	var phone := Phone.new()
	var surface := _surface(phone)
	phone.run(100)
	_leave_and_come_back(phone, surface, 300)
	assert_gt(_drawn_in(phone, 20000), 1000)
	assert_eq(surface.mended, 0)
	assert_eq(phone.visibility, [] as Array[int], "nobody touches a picture that is well")
	assert_eq(phone.errands, [] as Array[Array], "and it stops looking")


# --- the mend -----------------------------------------------------------------------------------------

func test_the_picture_comes_back_by_itself() -> void:
	var phone := Phone.new()
	var surface := _surface(phone)
	phone.picture_ms = 900
	phone.run(1000)
	_leave_and_come_back(phone, surface, 300)
	phone.picture_ms = 16
	phone.run(1000)
	assert_true(phone.surface_is_bad, "black")
	phone.run(PhoneSurface.LOOK_MS + PhoneSurface.SETTLE_MS)
	assert_eq(surface.mended, 1)
	assert_eq(phone.visibility, [PhoneSurface.INVISIBLE, PhoneSurface.VISIBLE] as Array[int])
	assert_gt(_drawn_in(phone, 1000), 50)
	assert_eq(phone.held, phone.shown)
	phone.run(PhoneSurface.LOOK_MS * PhoneSurface.LOOKS)
	assert_eq(surface.mended, 1, "once is enough")


func test_it_goes_black_after_a_picture_or_two() -> void:
	# The thread heard that it was back, drew, and only then lost the surface it had.
	var phone := Phone.new()
	var surface := _surface(phone)
	phone.events.append(surface.came_back)
	phone.run(PhoneSurface.LOOK_MS / 2)
	phone.surface_is_bad = true
	phone.run(PhoneSurface.LOOK_MS * 2 + PhoneSurface.SETTLE_MS)
	assert_eq(surface.mended, 1)
	assert_gt(_drawn_in(phone, 1000), 50)


func test_a_long_load_taken_for_it_loses_nothing() -> void:
	var phone := Phone.new()
	var surface := _surface(phone)
	phone.run(50)
	phone.picture_ms = PhoneSurface.LOOK_MS * 2 + 500
	phone.events.append(surface.came_back)
	phone.run(1000)
	phone.picture_ms = 16
	phone.run(PhoneSurface.LOOK_MS * (PhoneSurface.LOOKS + 1))
	assert_gt(surface.mended, 0)
	assert_eq(phone.visibility.back(), PhoneSurface.VISIBLE)
	assert_gt(_drawn_in(phone, 1000), 50)


func test_a_phone_out_of_sight_is_left_alone() -> void:
	var phone := Phone.new()
	var surface := _surface(phone)
	phone.events.append(surface.came_back)
	phone.run(100)
	phone.events.append(surface.left)
	phone.run(20)
	phone.destroyed()
	phone.run(30000)
	assert_eq(surface.mended, 0)
	assert_eq(phone.errands, [] as Array[Array])
	# Back just before a look that was asked long ago would come: it counts from now.
	phone.created()
	phone.events.append(surface.came_back)
	phone.run(PhoneSurface.LOOK_MS - 50)
	phone.events.append(surface.left)
	phone.events.append(surface.came_back)
	phone.picture_ms = 1000
	phone.run(PhoneSurface.LOOK_MS)
	assert_eq(surface.mended, 0)


# --- the game -----------------------------------------------------------------------------------------

func test_a_run_alone_asks_when_it_is_in_front_again() -> void:
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()
	get_window().size = WIDE_PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	(frame.shell.screen as TitleScreen).name_prompt.skip()
	assert_eq(frame.surface.phone.call(), {}, "off a phone there is nothing to ask")
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	var phone := Phone.new()
	frame.surface.phone = phone.parts
	frame.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(frame.surface._away)
	assert_eq(phone.errands.size(), 0)
	frame.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_false(frame.surface._away)
	assert_eq(phone.errands.size(), 1, "it will look")
	NetManager.leave()
	FingerChecks.clear_glass(get_tree(), false)
