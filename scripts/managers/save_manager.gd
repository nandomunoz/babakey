extends Node


const SETTINGS_PATH: = "user://settings.cfg"
const VERSION: = 1

var _cfg: = ConfigFile.new()


func _enter_tree() -> void :
	_cfg.load(SETTINGS_PATH)
	_cfg.set_value("meta", "version", VERSION)


func get_value(section: String, key: String, default: Variant = null) -> Variant:
	return _cfg.get_value(section, key, default)


func set_value(section: String, key: String, value: Variant) -> void :
	_cfg.set_value(section, key, value)
	_cfg.save(SETTINGS_PATH)
