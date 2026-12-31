extends Node


const LOCALES: Array[String] = ["es", "en", "ar"]

const NAMES: = {"es": "Español", "en": "English", "ar": "العربية"}

var current: = "en"

var first_run: = true


func _ready() -> void :
	var saved: String = SaveManager.get_value("settings", "locale", "")
	first_run = saved == ""
	var forced: = url_locale()
	if forced != "":
		_apply(forced)
	else:
		_apply(saved if saved in LOCALES else detect())




# Web: ?lang=es|en|ar fuerza el idioma al cargar (depuración). No se guarda en los ajustes.
func url_locale() -> String:
	if not OS.has_feature("web"):
		return ""
	var value: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('lang') || ''", true)
	var code: = str(value).to_lower().replace("_", "-").get_slice("-", 0)
	if code in LOCALES:
		return code
	if code != "":
		push_warning("Idioma no válido en ?lang=. Valores: es, en, ar.")
	return ""


func detect() -> String:
	var lang: = OS.get_locale_language()
	return lang if lang in LOCALES else "en"


func set_locale(code: String) -> void :
	if code not in LOCALES:
		return
	_apply(code)
	first_run = false
	SaveManager.set_value("settings", "locale", code)
	if OS.has_feature("web"):
		# Para que la pantalla de carga (web/shell.html) salga en el mismo idioma.
		JavaScriptBridge.eval("try { localStorage.setItem('babakey-lang', '%s') } catch (e) {}" % code, true)


func is_rtl() -> bool:
	return current == "ar"


func format_time(seconds: float) -> String:
	var total: = int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [total / 60, total % 60]


func _update_title() -> void :
	get_tree().root.title = tr("GAME_TITLE")


func _apply(code: String) -> void :
	current = code
	TranslationServer.set_locale(code)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("document.documentElement.lang = '%s'" % code, true)
	# Diferido: al arrancar, Godot pone el título del proyecto después de los autoloads.
	_update_title.call_deferred()
	EventBus.locale_changed.emit(code)
