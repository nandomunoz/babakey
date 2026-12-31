class_name Fullscreen
extends RefCounted

# Pantalla completa. En web el navegador solo la permite tras un gesto del usuario:
# window.babakeyFs (web/head.js) la pide en el siguiente toque.


static func supported() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("!!(window.babakeyFs && babakeyFs.supported)", true))
	return not OS.has_feature("mobile")


# En web táctil está activada de serie; en escritorio, solo si se elige en Ajustes.
static func restore() -> void:
	if not supported():
		return
	var touch_web: = OS.has_feature("web") and InputSetup.mode == InputSetup.Mode.TOUCH
	if not SaveManager.get_value("settings", "fullscreen", touch_web):
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("babakeyFs.want = true", true)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


static func set_enabled(on: bool) -> void:
	SaveManager.set_value("settings", "fullscreen", on)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("babakeyFs.set(%s)" % ("true" if on else "false"), true)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


static func is_on() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("!!document.fullscreenElement", true))
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
