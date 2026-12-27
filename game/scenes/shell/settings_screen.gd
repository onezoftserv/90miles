class_name SettingsScreen
extends Control
## ui-shell "Settings": the player name, fullscreen, the scale, the pixel filter, the language, the
## volume and the "Comodidad" window, saved as soon as they change.

signal back_requested
## Fullscreen, the scale or the pixel filter changed: the shell re-applies the display.
signal display_changed
## comodidad: something in the "Comodidad" window changed; the shell hands it to whoever reads it.
signal comfort_changed
## "Sin malas palabras" changed: the shell hands it to Habla (las-malas-palabras).
signal speech_changed
## el-ingles: "Idioma" changed; the shell applies it and redraws the screen.
signal language_changed
## "Volumen" or something in the "Sonido" window changed: the shell applies them at once (sound-pass
## "Volume level").
signal volume_changed
## mijo-y-mija: the player picked a look, already saved: a man's words or a woman's go with it.
signal pinta_changed
## los-menus-en-grande: the size of the letters was changed in "Comodidad", already applied: whoever opened this window
## opens it again.
signal letters_changed

const SCALE_LABELS: Array[String] = ["Automática", "1×", "2×", "3×", "4×"]
## recetas-de-oficio: the row that opens the oficio window, with the background's Spanish name.
const OFICIO_TEXT: String = "Oficio: %s"
const OFICIO_NONE: String = "—"
## Loaded when the row is pressed, never preloaded.
const OFICIO_SCENE: String = "res://scenes/shell/oficio_screen.tscn"
## la-pinta: loaded when the row is pressed, never preloaded.
const PINTA_SCENE: String = "res://scenes/shell/pinta_screen.tscn"
## comodidad: loaded when the row is pressed, never preloaded.
const COMFORT_SCENE: String = "res://scenes/shell/comfort_screen.tscn"
## cada-cosa-a-su-volumen: loaded when the row is pressed, never preloaded.
const SOUND_SCENE: String = "res://scenes/shell/sound_screen.tscn"
## contar-un-fallo: loaded when the row is pressed, never preloaded.
const REPORT_SCENE: String = "res://scenes/shell/report_screen.tscn"

var settings: GameSettings = GameSettings.new()
## recetas-de-oficio: the oficio window while it is open, else null.
var oficio_screen: OficioScreen = null
## la-pinta: the look window while it is open, else null.
var pinta_screen: PintaScreen = null
## comodidad: the comfort window while it is open, else null.
var comfort_screen: ComfortScreen = null
## cada-cosa-a-su-volumen: the sound window while it is open, else null.
var sound_screen: SoundScreen = null
## contar-un-fallo: the window with the text about a fault while it is open, else null.
var report_screen: ReportScreen = null
# Shown by the run menu, so the windows over it are dark too.
var _in_run: bool = false

@onready var panel: Control = $Panel
@onready var name_label: Label = %NameLabel
@onready var name_field: LineEdit = %Name
@onready var oficio_button: Button = %Oficio
@onready var pinta_button: Button = %Pinta
@onready var fullscreen_box: CheckBox = %Fullscreen
@onready var scale_picker: OptionButton = %Scale
@onready var filter_picker: OptionButton = %PixelFilter
@onready var comfort_button: Button = %Comfort
@onready var sound_button: Button = %Sound
@onready var report_button: Button = %Report
@onready var language_picker: OptionButton = %Language
@onready var soft_speech_box: CheckBox = %SoftSpeech
@onready var volume_down: Button = %VolumeDown
@onready var volume_up: Button = %VolumeUp
@onready var volume_value: Label = %VolumeValue
## a-la-entrada: the volume as cells, between its two buttons.
@onready var volume_bar: LevelBar = %VolumeBar
@onready var back_button: Button = %Back


func _ready() -> void:
	for label: String in SCALE_LABELS:
		scale_picker.add_item(label)
	for label: String in PixelFilter.LABELS:
		filter_picker.add_item(label)
	name_field.max_length = GameSettings.MAX_NAME_LENGTH
	name_field.text_submitted.connect(_on_name)
	PadKeyboard.serve(name_field, PadKeyboard.Kind.NAME, name_label.text)
	name_field.focus_exited.connect(func() -> void: _on_name(name_field.text))
	oficio_button.pressed.connect(open_oficio)
	pinta_button.pressed.connect(open_pinta)
	fullscreen_box.toggled.connect(_on_fullscreen)
	scale_picker.item_selected.connect(_on_scale)
	filter_picker.item_selected.connect(_on_filter)
	comfort_button.pressed.connect(open_comfort)
	sound_button.pressed.connect(open_sound)
	report_button.pressed.connect(open_report)
	soft_speech_box.toggled.connect(_on_soft_speech)
	for label: String in Habla.LOCALE_LABELS:
		language_picker.add_item(label)
	language_picker.item_selected.connect(_on_language)
	volume_down.pressed.connect(step_volume.bind(-1))
	volume_up.pressed.connect(step_volume.bind(1))
	volume_bar.picked.connect(func(level: int) -> void: step_volume(level - settings.volume))
	_show_volume()
	back_button.pressed.connect(_back)
	if TouchNames.on:
		_hide_display()
	# a-la-primera: never the name: a field with the focus takes the keys, so W and S wrote in it, the arrows
	# went nowhere and the first Esc only left the field.
	language_picker.grab_focus()


## Shows `source` and saves into it from now on.
func bind(source: GameSettings) -> void:
	settings = source
	_show_name()
	name_field.caret_column = name_field.text.length()
	_show_oficio()
	fullscreen_box.set_pressed_no_signal(settings.fullscreen)
	scale_picker.select(settings.ui_scale)
	filter_picker.select(settings.pixel_filter)
	soft_speech_box.set_pressed_no_signal(settings.soft_speech)
	language_picker.select(maxi(Habla.LOCALES.find(settings.language), 0))
	_show_volume()
	if not settings.fullscreen_switched.is_connected(_show_fullscreen):
		settings.fullscreen_switched.connect(_show_fullscreen)


# F11 was pressed with Ajustes open.
func _show_fullscreen() -> void:
	fullscreen_box.set_pressed_no_signal(settings.fullscreen)


# con-los-dedos: a phone's picture always fills its glass, so these three settings have nothing to choose.
func _hide_display() -> void:
	for row: Control in [fullscreen_box, scale_picker, filter_picker, %ScaleRow, %FilterRow]:
		row.visible = false


## Inside a run the session already sent the name, so the run menu shows every setting but it
## (run-menu design D4); the focus moves to the first setting left.
func hide_name() -> void:
	_in_run = true
	name_field.release_focus()
	# recetas-de-oficio: the background was sent with the run too, so its row goes as well.
	for row: Control in [name_label, name_field, oficio_button, pinta_button, %NameRow, %Who]:
		row.visible = false
	language_picker.grab_focus()


## recetas-de-oficio: opens the oficio window over the settings; it saves the pick itself.
func open_oficio() -> void:
	if oficio_screen != null:
		return
	oficio_screen = (load(OFICIO_SCENE) as PackedScene).instantiate() as OficioScreen
	add_child(oficio_screen)
	MenuLook.hold_behind(panel, true)
	oficio_screen.closed.connect(_on_oficio_closed)
	oficio_screen.ask(settings)


## la-pinta: opens the look window over the settings; it saves each change itself. Inside a run
## the row is hidden: the look was fixed when the body spawned.
func open_pinta() -> void:
	if pinta_screen != null:
		return
	pinta_screen = (load(PINTA_SCENE) as PackedScene).instantiate() as PintaScreen
	add_child(pinta_screen)
	MenuLook.hold_behind(panel, true)
	pinta_screen.changed.connect(func(_pinta: String) -> void: pinta_changed.emit())
	pinta_screen.closed.connect(_on_pinta_closed)
	pinta_screen.ask(settings)


func _on_pinta_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if pinta_screen != null:
		pinta_screen.queue_free()
		pinta_screen = null
	_show_name()
	_show_oficio()
	pinta_button.grab_focus()


func _on_oficio_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if oficio_screen != null:
		oficio_screen.queue_free()
		oficio_screen = null
	_show_oficio()
	oficio_button.grab_focus()


func _show_oficio() -> void:
	if oficio_button == null:
		return
	var data := GameState.content.get_entry(&"backgrounds", settings.background_id) as BackgroundData
	oficio_button.text = Habla.t(OFICIO_TEXT) % (Habla.field(data, "name") if data != null else OFICIO_NONE)


func _unhandled_input(event: InputEvent) -> void:
	if oficio_screen != null or pinta_screen != null or comfort_screen != null or sound_screen != null or report_screen != null:
		return
	if event.is_action_pressed(&"ui_cancel"):
		_back()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


func _back() -> void:
	_on_name(name_field.text)
	back_requested.emit()


func _on_name(text: String) -> void:
	settings.player_name = text
	_show_name()
	settings.save()


func _show_name() -> void:
	name_field.placeholder_text = GameSettings.called(GameSettings.DEFAULT_NAME)
	name_field.text = GameSettings.called(settings.player_name)


func _on_fullscreen(on: bool) -> void:
	settings.fullscreen = on
	settings.save()
	display_changed.emit()


func _on_scale(index: int) -> void:
	settings.ui_scale = index
	settings.save()
	display_changed.emit()


func _on_filter(index: int) -> void:
	settings.pixel_filter = index as PixelFilter.Mode
	settings.save()
	display_changed.emit()


## "Volumen" `direction` steps of 10 %, down (below 0) or up, from 0 to 100 %: saved and applied at once
## (menu-clarity group 6, sound-pass owner decision Q1 A).
func step_volume(direction: int) -> void:
	var before: int = settings.volume
	settings.volume = settings.volume + direction
	_show_volume()
	if settings.volume == before:
		return
	settings.save()
	volume_changed.emit()


func _show_volume() -> void:
	if volume_value == null:
		return
	volume_value.text = "%d %%" % (settings.volume * 100 / GameSettings.MAX_VOLUME)
	volume_bar.level = settings.volume
	volume_down.disabled = settings.volume <= 0
	volume_up.disabled = settings.volume >= GameSettings.MAX_VOLUME


## comodidad: opens the "Comodidad" window over the settings, on paper or dark as they are; it saves
## each change itself.
func open_comfort() -> void:
	if comfort_screen != null:
		return
	comfort_screen = (load(COMFORT_SCENE) as PackedScene).instantiate() as ComfortScreen
	add_child(comfort_screen)
	MenuLook.hold_behind(panel, true)
	comfort_screen.changed.connect(_on_comfort_changed)
	comfort_screen.closed.connect(_on_comfort_closed)
	comfort_screen.ask(settings)
	if _in_run:
		MenuLook.to_run(comfort_screen)


func _on_comfort_changed() -> void:
	var before: Letra.Size = Letra.size
	comfort_changed.emit()
	if Letra.size != before and not TouchNames.on:
		letters_changed.emit()


func _on_comfort_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if comfort_screen != null:
		comfort_screen.queue_free()
		comfort_screen = null
	comfort_button.grab_focus()


## cada-cosa-a-su-volumen: opens the "Sonido" window over the settings, as "Comodidad" opens.
func open_sound() -> void:
	if sound_screen != null:
		return
	sound_screen = (load(SOUND_SCENE) as PackedScene).instantiate() as SoundScreen
	add_child(sound_screen)
	MenuLook.hold_behind(panel, true)
	sound_screen.changed.connect(volume_changed.emit)
	sound_screen.closed.connect(_on_sound_closed)
	sound_screen.ask(settings)
	if _in_run:
		MenuLook.to_run(sound_screen)


func _on_sound_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if sound_screen != null:
		sound_screen.queue_free()
		sound_screen = null
	_show_volume()
	sound_button.grab_focus()


## contar-un-fallo: opens the text about a fault over the settings, as "Sonido" opens.
func open_report() -> void:
	if report_screen != null:
		return
	report_screen = (load(REPORT_SCENE) as PackedScene).instantiate() as ReportScreen
	add_child(report_screen)
	MenuLook.hold_behind(panel, true)
	report_screen.closed.connect(_on_report_closed)
	if _in_run:
		MenuLook.to_run(report_screen)
	report_screen.ask(settings)


func _on_report_closed() -> void:
	MenuLook.hold_behind(panel, false)
	if report_screen != null:
		report_screen.queue_free()
		report_screen = null
	report_button.grab_focus()


func _on_soft_speech(on: bool) -> void:
	settings.soft_speech = on
	settings.save()
	speech_changed.emit()


func _on_language(index: int) -> void:
	settings.language = Habla.LOCALES[clampi(index, 0, Habla.LOCALES.size() - 1)]
	settings.save()
	language_changed.emit()
	_show_oficio()
