class_name BootWindow
extends RefCounted
## abre-como-se-cerro (ui-shell "The game opens as its window was"): the engine makes the window and shows the
## boot picture before any script runs, so a game kept on the whole screen waited in a small window and jumped.
## The game leaves the engine a few lines of project settings in FILE (the project's `project_settings_override`),
## which it reads before it opens a window: whole screen or not, the window's size and place, and the boot picture at
## the very scale the title has. Lines that cannot be read cost nothing: the game opens as the first time.

const FILE: String = "user://ventana.cfg"
## The boot picture enlarged by whole pixels, for a whole screen that is no whole number of times the view.
const PICTURE: String = "user://ventana.png"
const SPLASH: Texture2D = preload("res://assets/art/ui/boot_splash.png")
const HEAD: String = "; Written by the game each time its window changes, so that the next time it opens the same.\n; It can be deleted at any time.\nconfig_version=5\n"
const TMP: String = ".tmp"


## The lines for a window of `size` px at `corner`.
static func window_lines(size: Vector2i, corner: Vector2i) -> String:
	return HEAD + "\n[display]\n\nwindow/size/mode=%d\nwindow/size/window_width_override=%d\nwindow/size/window_height_override=%d\nwindow/size/initial_position_type=0\nwindow/size/initial_position=%s\n" % [
		DisplayServer.WINDOW_MODE_WINDOWED, size.x, size.y, var_to_str(corner)]


## The lines for the whole of a screen of `screen` px. Black where the picture ends, as in the game.
static func whole_lines(screen: Vector2i) -> String:
	var boot: String = "boot_splash/bg_color=Color(0, 0, 0, 1)\n"
	if own_scale(screen) > 0:
		boot += "boot_splash/image=\"%s\"\nboot_splash/stretch_mode=0\n" % PICTURE
	return HEAD + "\n[application]\n\n%s\n[display]\n\nwindow/size/mode=%d\n" % [boot, DisplayServer.WINDOW_MODE_FULLSCREEN]


## How many times the view is enlarged on a whole screen of `screen` px when the engine by itself would stretch the
## boot picture to another size than that; 0 when both are the same.
static func own_scale(screen: Vector2i) -> int:
	# The engine fits it to the height of a screen that lies and to the width of one that stands, and cuts the rest.
	var fitted: float = float(screen.y) / DisplayFit.BASE_SIZE.y if screen.x > screen.y else float(screen.x) / DisplayFit.BASE_SIZE.x
	var scale: int = DisplayFit.best_scale(screen)
	return 0 if is_equal_approx(fitted, float(scale)) else scale


## The boot picture `scale` times as large, by whole pixels.
static func picture(scale: int) -> Image:
	var large: Image = SPLASH.get_image().duplicate() as Image
	large.resize(large.get_width() * scale, large.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return large


## Leaves `lines` for the next time, when they are not there already, with the picture they name (`scale` times the
## boot picture, 0: none).
static func keep(lines: String, scale: int = 0, file: String = FILE, picture_file: String = PICTURE) -> void:
	# The picture's own mark: a new version may bring another one.
	var text: String = lines if scale == 0 else "%s; picture %d of %d\n" % [lines, scale, hash(SPLASH.get_image().get_data())]
	if FileAccess.get_file_as_string(file) == text and (scale == 0 or FileAccess.file_exists(picture_file)):
		return
	if scale > 0 and picture(scale).save_png(picture_file) != OK:
		return
	var out := FileAccess.open(file + TMP, FileAccess.WRITE)
	if out == null:
		return
	out.store_string(text)
	out.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(file + TMP), ProjectSettings.globalize_path(file))


## The next time the game opens as the first one.
static func forget(file: String = FILE) -> void:
	if FileAccess.file_exists(file):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
