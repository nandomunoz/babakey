extends Node


enum KeysState{IN_PANTS, IN_INVENTORY, RETURNED}
enum Difficulty{EASY, NORMAL, HARD}
enum Goal{GET_KEYS, RETURN_KEYS}

const CHARACTER_PATHS: Array[String] = [
	"res://data/characters/osama.tres", 
	"res://data/characters/basma.tres", 
	"res://data/characters/hamude.tres", 
	"res://data/characters/hosam.tres", 
]

const SCOLD_TIME: = 2.6


const CHASE_MAX: = 30.0


const RECOVER_DELAY: = 3.0

const SHEEP_SLEEP: = 0.4

var difficulty: Difficulty = Difficulty.NORMAL
var character: CharacterStats
var goal: Goal = Goal.GET_KEYS

var keys_state: KeysState = KeysState.IN_PANTS
var max_zzz: = 3
var zzz: = 3

var sleep: = 3.0
var _quiet: = 0.0
var zzz_lost_total: = 0
var candies: = 0
var level_time: = 0.0
var level_running: = false

var checkpoint_pos: = Vector2.ZERO
var _checkpoint_keys: KeysState = KeysState.IN_PANTS
var _waking: = false

var _wake_phase: = 0
var _wake_t: = 0.0


func _ready() -> void :
	character = load(CHARACTER_PATHS[0])


func _physics_process(delta: float) -> void :
	if level_running and _waking and _wake_phase > 0:
		_wake_t += delta
		if _wake_phase == 1 and _wake_t >= CHASE_MAX:
			player_caught()
		elif _wake_phase == 2 and _wake_t >= SCOLD_TIME:
			_wake_phase = 0
			EventBus.game_over.emit()
	if level_running and not _waking:
		level_time += delta
		_quiet += delta
		if _quiet >= DifficultyRules.number(&"recover_delay") and sleep < float(max_zzz):
			_set_sleep(minf(float(max_zzz), sleep + DifficultyRules.number(&"recover_rate") * delta))



func choose_difficulty(level: int) -> void :
	difficulty = level as Difficulty
	SaveManager.set_value("settings", "difficulty", level)



func playable_characters() -> Array[CharacterStats]:
	var list: Array[CharacterStats] = []
	for stats in characters():
		if stats.available:
			list.append(stats)
	return list


func characters() -> Array[CharacterStats]:
	var list: Array[CharacterStats] = []
	for path in CHARACTER_PATHS:
		list.append(load(path))
	return list


func start_level(level_goal: Goal, spawn: Vector2) -> void :
	goal = level_goal
	max_zzz = int(DifficultyRules.value(&"hearts"))
	zzz = max_zzz
	sleep = float(max_zzz)
	_quiet = 0.0
	zzz_lost_total = 0
	candies = 0
	level_time = 0.0
	level_running = true
	_waking = false
	_wake_phase = 0
	keys_state = KeysState.IN_PANTS if goal == Goal.GET_KEYS else KeysState.IN_INVENTORY
	checkpoint_pos = spawn
	_checkpoint_keys = keys_state
	NoiseSystem.reset()
	EventBus.keys_state_changed.emit(keys_state)
	EventBus.zzz_changed.emit(zzz, max_zzz)
	EventBus.sleep_changed.emit(sleep, max_zzz)
	EventBus.candies_changed.emit(candies)
	EventBus.level_started.emit()




func take_keys() -> bool:
	if keys_state != KeysState.IN_PANTS:
		return false
	_set_keys(KeysState.IN_INVENTORY)
	return true


func return_keys() -> bool:
	if keys_state != KeysState.IN_INVENTORY:
		return false
	_set_keys(KeysState.RETURNED)
	return true


func goal_reached() -> bool:
	if goal == Goal.GET_KEYS:
		return keys_state == KeysState.IN_INVENTORY
	return keys_state == KeysState.RETURNED




func set_checkpoint(pos: Vector2) -> void :
	if DifficultyRules.value(&"checkpoints"):
		checkpoint_pos = pos
		_checkpoint_keys = keys_state
	_set_sleep(float(max_zzz))
	EventBus.checkpoint_reached.emit(pos)



func count_sheep() -> void :
	candies += 1
	EventBus.candies_changed.emit(candies)
	if level_running and not _waking:
		_set_sleep(minf(float(max_zzz), sleep + SHEEP_SLEEP))
		EventBus.father_soothed.emit()


func add_candy() -> void :
	count_sheep()


func lose_zzz(pos: Vector2) -> void :
	disturb(1.0, pos)



func disturb(amount: float, pos: Vector2) -> void :
	if not level_running or _waking or sleep <= 0.0 or amount <= 0.0:
		return
	_quiet = 0.0
	var before: = zzz
	_set_sleep(maxf(0.0, sleep - amount))
	EventBus.father_disturbed.emit(amount, pos)
	if zzz < before:
		zzz_lost_total += before - zzz
		EventBus.zzz_lost.emit(pos)
	if sleep <= 0.0:
		_wake_father()



func alertness() -> float:
	return 1.0 - sleep / float(maxi(1, max_zzz))


func _set_sleep(value: float) -> void :
	if is_equal_approx(value, sleep):
		return
	sleep = value
	var whole: = ceili(sleep - 0.0001)
	if whole != zzz:
		zzz = whole
		EventBus.zzz_changed.emit(zzz, max_zzz)
	EventBus.sleep_changed.emit(sleep, max_zzz)


func finish_level() -> void :


	if not level_running or _wake_phase == 2 or not goal_reached():
		return
	level_running = false
	EventBus.level_finished.emit({
		"zzz_lost": zzz_lost_total, 
		"time": level_time, 
		"candies": candies, 
	})


func _set_keys(state: KeysState) -> void :
	keys_state = state
	EventBus.keys_state_changed.emit(keys_state)


func _wake_father() -> void :
	_waking = true
	_wake_phase = 1
	_wake_t = 0.0
	EventBus.father_woke.emit()



func player_caught() -> void :
	if not level_running or not _waking or _wake_phase != 1:
		return
	_wake_phase = 2
	_wake_t = 0.0
	EventBus.player_caught.emit()


func is_waking() -> bool:
	return _waking



func retry_from_checkpoint() -> void :
	if not level_running or not _waking:
		return
	_waking = false
	_wake_phase = 0
	_quiet = 0.0
	_set_sleep(float(max_zzz))
	_set_keys(_checkpoint_keys)
	NoiseSystem.reset()
	EventBus.player_respawned.emit()
